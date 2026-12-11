#define _GNU_SOURCE
#include <dlfcn.h>
#include <gtk/gtk.h>
#include <gtk4-layer-shell.h>
#include <locale.h>
#include <time.h>

void rywent_style_task_rows(GtkWidget *flow, gpointer data);

void gtk_layer_set_exclusive_zone(GtkWindow *window, int zone)
{
    void (*set_zone)(GtkWindow *, int) = dlsym(RTLD_NEXT, "gtk_layer_set_exclusive_zone");
    /* A negative zone ignores the space reserved by other layer surfaces. */
    if (g_strcmp0(g_getenv("RYWENT_SWAYNC_FULL_HEIGHT"), "1") == 0 &&
        g_strcmp0(gtk_layer_get_namespace(window), "swaync-control-center") == 0)
        zone = -1;

    set_zone(window, zone);
}

/* The stock SwayNC calendar exposes no shell action in its JSON config. */
static GDateTime *selected_date;
static char *queued_date;
static gboolean command_running;
static guint dispatch_timer;

static gboolean dispatch_date(gpointer data);

static void command_done(GObject *process, GAsyncResult *result, gpointer data)
{
    g_autoptr(GError) error = NULL;
    if (!g_subprocess_wait_check_finish(G_SUBPROCESS(process), result, &error))
        g_warning("Rywent calendar: %s", error->message);

    command_running = FALSE;
    if (queued_date && !dispatch_timer)
        dispatch_timer = g_idle_add(dispatch_date, NULL);
}

static gboolean dispatch_date(gpointer data)
{
    dispatch_timer = 0;
    if (command_running || !queued_date)
        return G_SOURCE_REMOVE;

    g_autofree char *date = g_steal_pointer(&queued_date);
    g_autoptr(GError) error = NULL;
    g_autoptr(GSubprocess) process =
        g_subprocess_new(G_SUBPROCESS_FLAGS_NONE, &error,
                         g_getenv("RYWENT_CALENDAR_COMMAND"), "--select-date", date, NULL);
    if (!process) {
        g_warning("Rywent calendar: %s", error->message);
        return G_SOURCE_REMOVE;
    }

    command_running = TRUE;
    g_subprocess_wait_check_async(process, NULL, command_done, NULL);
    return G_SOURCE_REMOVE;
}

static GtkWidget *calendar_section(GtkWidget *widget)
{
    for (GtkWidget *parent = gtk_widget_get_parent(widget); parent;
         parent = gtk_widget_get_parent(parent)) {
        if (gtk_widget_has_css_class(parent, "rywent-calendar"))
            return parent;
    }
    return NULL;
}

static gboolean same_month(GDateTime *first, GDateTime *second)
{
    return first && second &&
           g_date_time_get_year(first) == g_date_time_get_year(second) &&
           g_date_time_get_month(first) == g_date_time_get_month(second);
}

static gboolean same_day(GDateTime *first, GDateTime *second)
{
    return same_month(first, second) &&
           g_date_time_get_day_of_month(first) == g_date_time_get_day_of_month(second);
}

static void update_selected_style(GtkCalendar *calendar, GParamSpec *property, gpointer data)
{
    GtkWidget *widget = GTK_WIDGET(calendar);
    if (!calendar_section(widget))
        return;

    g_autoptr(GDateTime) visible_date = gtk_calendar_get_date(calendar);
    if (same_day(visible_date, selected_date))
        gtk_widget_add_css_class(widget, "rywent-picked-date");
    else
        gtk_widget_remove_css_class(widget, "rywent-picked-date");

    GtkWidget *today_button = g_object_get_data(G_OBJECT(widget), "rywent-today-button");
    if (today_button) {
        g_autoptr(GDateTime) today = g_date_time_new_now_local();
        gtk_widget_set_visible(today_button, !same_month(visible_date, today));
    }
}

static void calendar_selected(GtkCalendar *calendar, gpointer data)
{
    GtkWidget *widget = GTK_WIDGET(calendar);
    if (!gtk_widget_get_mapped(widget) || !calendar_section(widget))
        return;

    g_autoptr(GDateTime) date = gtk_calendar_get_date(calendar);
    if (same_day(date, selected_date))
        return;

    g_clear_pointer(&selected_date, g_date_time_unref);
    selected_date = g_date_time_ref(date);
    update_selected_style(calendar, NULL, NULL);
    g_free(queued_date);
    queued_date = g_date_time_format(date, "%Y-%m-%d");
    if (dispatch_timer)
        g_source_remove(dispatch_timer);
    dispatch_timer = g_timeout_add(75, dispatch_date, NULL);
}

static void pick_current_cell(GtkGestureClick *gesture, int count, double x, double y, gpointer data)
{
    GtkWidget *calendar = gtk_event_controller_get_widget(GTK_EVENT_CONTROLLER(gesture));
    GtkWidget *cell = gtk_widget_pick(calendar, x, y, GTK_PICK_DEFAULT);
    /* GTK skips day-selected if navigation already left this cell selected. */
    if (cell && gtk_widget_has_css_class(cell, "day-number") &&
        !gtk_widget_has_css_class(cell, "other-month") &&
        (gtk_widget_get_state_flags(cell) & GTK_STATE_FLAG_SELECTED))
        calendar_selected(GTK_CALENDAR(calendar), NULL);
}

static void go_to_today(GtkButton *button, GtkCalendar *calendar)
{
    g_autoptr(GDateTime) today = g_date_time_new_now_local();
    gtk_calendar_set_date(calendar, today);
    calendar_selected(calendar, NULL);
}

static gboolean format_clock(time_t now, char *text, size_t size)
{
    struct tm local;
    locale_t english = newlocale(LC_TIME_MASK, "C", NULL);
    if (!english)
        return FALSE;
    gboolean formatted = localtime_r(&now, &local) &&
        strftime_l(text, size, "Today's %A %d %b, %H:%M:%S", &local, english);
    freelocale(english);
    return formatted;
}

static gboolean refresh_clock(gpointer data)
{
    GtkWidget *calendar = data;
    if (!gtk_widget_get_mapped(calendar)) {
        g_object_set_data(G_OBJECT(calendar), "rywent-clock-timer", NULL);
        return G_SOURCE_REMOVE;
    }

    GtkWidget *section = calendar_section(calendar);
    GtkWidget *panel = section ? gtk_widget_get_parent(section) : NULL;
    if (!panel)
        return G_SOURCE_CONTINUE;

    for (GtkWidget *child = gtk_widget_get_first_child(panel); child;
         child = gtk_widget_get_next_sibling(child)) {
        if (!gtk_widget_has_css_class(child, "rywent-header"))
            continue;
        GtkWidget *label = gtk_widget_get_first_child(child);
        if (!GTK_IS_LABEL(label))
            break;
        char text[96];
        if (format_clock(time(NULL), text, sizeof(text)))
            gtk_label_set_text(GTK_LABEL(label), text);
        break;
    }
    return G_SOURCE_CONTINUE;
}

static void calendar_unmapped(GtkWidget *widget, gpointer data)
{
    guint timer = GPOINTER_TO_UINT(g_object_get_data(G_OBJECT(widget), "rywent-clock-timer"));
    if (timer) {
        g_source_remove(timer);
        g_object_set_data(G_OBJECT(widget), "rywent-clock-timer", NULL);
    }
}

static void calendar_mapped(GtkWidget *widget, gpointer data)
{
    if (!calendar_section(widget))
        return;

    /* Reloading the config replaces the calendar, so restore the clicked date. */
    if (selected_date)
        gtk_calendar_set_date(GTK_CALENDAR(widget), selected_date);
    GtkWidget *container = gtk_widget_get_parent(widget);
    if (GTK_IS_BOX(container) && !g_object_get_data(G_OBJECT(widget), "rywent-today-button")) {
        GtkWidget *today = gtk_button_new_with_label("Today");
        gtk_widget_add_css_class(today, "rywent-calendar-today");
        gtk_widget_set_halign(today, GTK_ALIGN_END);
        g_signal_connect_object(today, "clicked", G_CALLBACK(go_to_today), widget, 0);
        gtk_box_append(GTK_BOX(container), today);
        g_object_set_data(G_OBJECT(widget), "rywent-today-button", today);
    }
    update_selected_style(GTK_CALENDAR(widget), NULL, NULL);
    refresh_clock(widget);
    guint timer = g_timeout_add_seconds_full(G_PRIORITY_DEFAULT, 1, refresh_clock,
                                             g_object_ref(widget), g_object_unref);
    g_object_set_data(G_OBJECT(widget), "rywent-clock-timer", GUINT_TO_POINTER(timer));
}

GtkWidget *gtk_calendar_new(void)
{
    GtkWidget *(*create_calendar)(void) = dlsym(RTLD_NEXT, "gtk_calendar_new");
    GtkWidget *widget = create_calendar();
    if (!g_getenv("RYWENT_CALENDAR_COMMAND"))
        return widget;

    const char *initial_date = g_getenv("RYWENT_CALENDAR_DATE");
    if (!selected_date && initial_date) {
        g_autofree char *timestamp = g_strconcat(initial_date, "T12:00:00", NULL);
        g_autoptr(GTimeZone) local = g_time_zone_new_local();
        selected_date = g_date_time_new_from_iso8601(timestamp, local);
    }
    g_signal_connect(widget, "map", G_CALLBACK(calendar_mapped), NULL);
    g_signal_connect(widget, "unmap", G_CALLBACK(calendar_unmapped), NULL);
    g_signal_connect(widget, "day-selected", G_CALLBACK(calendar_selected), NULL);
    g_signal_connect(widget, "notify::date", G_CALLBACK(update_selected_style), NULL);
    GtkGesture *press = gtk_gesture_click_new();
    gtk_gesture_single_set_button(GTK_GESTURE_SINGLE(press), GDK_BUTTON_PRIMARY);
    gtk_event_controller_set_propagation_phase(GTK_EVENT_CONTROLLER(press), GTK_PHASE_CAPTURE);
    g_signal_connect(press, "pressed", G_CALLBACK(pick_current_cell), NULL);
    gtk_widget_add_controller(widget, GTK_EVENT_CONTROLLER(press));
    return widget;
}

GtkWidget *gtk_flow_box_new(void)
{
    GtkWidget *(*create_flow_box)(void) = dlsym(RTLD_NEXT, "gtk_flow_box_new");
    GtkWidget *widget = create_flow_box();
    if (g_getenv("RYWENT_CALENDAR_COMMAND"))
        g_signal_connect(widget, "map", G_CALLBACK(rywent_style_task_rows), NULL);
    return widget;
}
