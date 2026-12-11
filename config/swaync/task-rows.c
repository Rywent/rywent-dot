#include <gtk/gtk.h>
#include <json-glib/json-glib.h>

typedef struct {
    char *id;
    GtkWidget *title;
    GtkWidget *details;
    GtkWidget *editor;
    GtkWidget *edit;
    GtkWidget *remove;
    GtkWidget *save;
    GtkWidget *cancel;
} TaskRow;

static GHashTable *expanded_tasks;

static void free_row(gpointer data)
{
    TaskRow *row = data;
    g_free(row->id);
    g_free(row);
}

static void task_command_done(GObject *process, GAsyncResult *result, gpointer data)
{
    g_autoptr(GError) error = NULL;
    if (!g_subprocess_wait_check_finish(G_SUBPROCESS(process), result, &error))
        g_warning("Rywent tasks: %s", error->message);
}

static gboolean run_task_command(TaskRow *row, const char *action, const char *text)
{
    const char *command = g_getenv("RYWENT_CALENDAR_COMMAND");
    const char *argv[] = {command, action, row->id, text, NULL};
    g_autoptr(GError) error = NULL;
    g_autoptr(GSubprocess) process =
        g_subprocess_newv(argv, G_SUBPROCESS_FLAGS_NONE, &error);
    if (!process) {
        g_warning("Rywent tasks: %s", error->message);
        return FALSE;
    }

    g_subprocess_wait_check_async(process, NULL, task_command_done, NULL);
    return TRUE;
}

static void set_editing(TaskRow *row, gboolean editing)
{
    gtk_widget_set_visible(row->editor, editing);
    gtk_widget_set_visible(row->edit, !editing);
    gtk_widget_set_visible(row->remove, !editing);
    gtk_widget_set_visible(row->save, editing);
    gtk_widget_set_visible(row->cancel, editing);
    gtk_button_set_label(GTK_BUTTON(row->remove), "Delete");
}

static void set_expanded(TaskRow *row, gboolean expanded)
{
    gtk_widget_set_visible(row->details, expanded);
    gtk_label_set_wrap(GTK_LABEL(row->title), expanded);
    gtk_label_set_single_line_mode(GTK_LABEL(row->title), !expanded);
    gtk_label_set_ellipsize(GTK_LABEL(row->title),
                            expanded ? PANGO_ELLIPSIZE_NONE : PANGO_ELLIPSIZE_END);
    if (expanded)
        g_hash_table_add(expanded_tasks, g_strdup(row->id));
    else {
        set_editing(row, FALSE);
        g_hash_table_remove(expanded_tasks, row->id);
    }
}

static void toggle_expanded(GtkButton *button, TaskRow *row)
{
    set_expanded(row, !gtk_widget_get_visible(row->details));
}

static void toggle_done(GtkButton *button, TaskRow *row)
{
    run_task_command(row, "--toggle-task", NULL);
}

static void edit_task(GtkButton *button, TaskRow *row)
{
    gtk_editable_set_text(GTK_EDITABLE(row->editor), gtk_label_get_text(GTK_LABEL(row->title)));
    set_editing(row, TRUE);
    gtk_widget_grab_focus(row->editor);
}

static void save_task(GtkWidget *widget, TaskRow *row)
{
    const char *text = gtk_editable_get_text(GTK_EDITABLE(row->editor));
    g_autofree char *trimmed = g_strdup(text);
    if (!*g_strstrip(trimmed))
        return;
    if (run_task_command(row, "--edit-task", text)) {
        gtk_label_set_text(GTK_LABEL(row->title), text);
        set_editing(row, FALSE);
    }
}

static void cancel_edit(GtkButton *button, TaskRow *row)
{
    set_editing(row, FALSE);
}

static void delete_task(GtkButton *button, TaskRow *row)
{
    if (g_str_equal(gtk_button_get_label(button), "Delete")) {
        gtk_button_set_label(button, "Confirm delete");
    } else if (run_task_command(row, "--delete-task", NULL)) {
        g_hash_table_remove(expanded_tasks, row->id);
        gtk_widget_set_sensitive(GTK_WIDGET(button), FALSE);
    }
}

static GtkWidget *task_button(GtkBox *box, const char *label, GCallback clicked, TaskRow *row)
{
    GtkWidget *button = gtk_button_new_with_label(label);
    g_signal_connect(button, "clicked", clicked, row);
    gtk_box_append(box, button);
    return button;
}

static GtkWidget *make_row(const char *id, const char *text, gboolean done)
{
    TaskRow *row = g_new0(TaskRow, 1);
    row->id = g_strdup(id);

    GtkWidget *card = gtk_box_new(GTK_ORIENTATION_VERTICAL, 4);
    gtk_widget_add_css_class(card, "rywent-task-card");
    gtk_widget_set_hexpand(card, TRUE);
    g_object_set_data_full(G_OBJECT(card), "rywent-task-row", row, free_row);

    GtkWidget *line = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 8);
    gtk_box_append(GTK_BOX(card), line);
    GtkWidget *check = task_button(GTK_BOX(line), done ? "✓" : "", G_CALLBACK(toggle_done), row);
    gtk_widget_add_css_class(check, "rywent-task-check");
    gtk_widget_set_valign(check, GTK_ALIGN_START);
    if (done)
        gtk_widget_add_css_class(check, "done");
    gtk_accessible_update_property(GTK_ACCESSIBLE(check), GTK_ACCESSIBLE_PROPERTY_LABEL,
                                   done ? "Mark incomplete" : "Mark complete", -1);

    GtkWidget *title_button = gtk_button_new();
    gtk_widget_add_css_class(title_button, "rywent-task-title");
    gtk_widget_set_hexpand(title_button, TRUE);
    row->title = gtk_label_new(text);
    gtk_label_set_xalign(GTK_LABEL(row->title), 0.0f);
    gtk_label_set_wrap_mode(GTK_LABEL(row->title), PANGO_WRAP_WORD_CHAR);
    gtk_label_set_max_width_chars(GTK_LABEL(row->title), 40);
    gtk_button_set_child(GTK_BUTTON(title_button), row->title);
    g_signal_connect(title_button, "clicked", G_CALLBACK(toggle_expanded), row);
    gtk_box_append(GTK_BOX(line), title_button);

    row->details = gtk_box_new(GTK_ORIENTATION_VERTICAL, 5);
    gtk_widget_add_css_class(row->details, "rywent-task-details");
    gtk_box_append(GTK_BOX(card), row->details);
    row->editor = gtk_entry_new();
    gtk_accessible_update_property(GTK_ACCESSIBLE(row->editor), GTK_ACCESSIBLE_PROPERTY_LABEL,
                                   "Task text", -1);
    g_signal_connect(row->editor, "activate", G_CALLBACK(save_task), row);
    gtk_box_append(GTK_BOX(row->details), row->editor);

    GtkWidget *actions = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 6);
    gtk_box_append(GTK_BOX(row->details), actions);
    row->edit = task_button(GTK_BOX(actions), "Edit", G_CALLBACK(edit_task), row);
    row->remove = task_button(GTK_BOX(actions), "Delete", G_CALLBACK(delete_task), row);
    gtk_widget_add_css_class(row->remove, "rywent-task-delete");
    row->save = task_button(GTK_BOX(actions), "Save", G_CALLBACK(save_task), row);
    row->cancel = task_button(GTK_BOX(actions), "Cancel", G_CALLBACK(cancel_edit), row);
    set_editing(row, FALSE);
    set_expanded(row, g_hash_table_contains(expanded_tasks, id));
    return card;
}

static JsonObject *parse_object(JsonParser *parser, const char *path)
{
    if (!json_parser_load_from_file(parser, path, NULL))
        return NULL;
    JsonNode *root = json_parser_get_root(parser);
    return root && JSON_NODE_HOLDS_OBJECT(root) ? json_node_get_object(root) : NULL;
}

void rywent_style_task_rows(GtkWidget *flow, gpointer data)
{
    GtkWidget *parent = gtk_widget_get_parent(flow);
    const char *state_dir = g_getenv("RYWENT_TASK_STATE_DIR");
    if (!state_dir || !parent || !gtk_widget_has_css_class(parent, "rywent-task-list") ||
        g_object_get_data(G_OBJECT(flow), "rywent-task-list-ready"))
        return;

    g_autofree char *dashboard_path = g_build_filename(state_dir, "dashboard.json", NULL);
    g_autofree char *tasks_path = g_build_filename(state_dir, "tasks.json", NULL);
    g_autoptr(JsonParser) dashboard_parser = json_parser_new();
    g_autoptr(JsonParser) tasks_parser = json_parser_new();
    JsonObject *dashboard = parse_object(dashboard_parser, dashboard_path);
    JsonObject *task_store = parse_object(tasks_parser, tasks_path);
    if (!dashboard || !task_store)
        return;

    const char *date = json_object_get_string_member_with_default(dashboard, "selected_date", NULL);
    JsonNode *entries = json_object_get_member(task_store, "tasks");
    if (!date || !entries || !JSON_NODE_HOLDS_ARRAY(entries))
        return;

    g_object_set_data(G_OBJECT(flow), "rywent-task-list-ready", GINT_TO_POINTER(1));
    gtk_flow_box_remove_all(GTK_FLOW_BOX(flow));
    if (json_object_get_boolean_member_with_default(dashboard, "tasks_collapsed", FALSE))
        return;

    if (!expanded_tasks)
        expanded_tasks = g_hash_table_new_full(g_str_hash, g_str_equal, g_free, NULL);
    JsonArray *tasks = json_node_get_array(entries);
    for (guint i = 0; i < json_array_get_length(tasks); i++) {
        JsonObject *task = json_array_get_object_element(tasks, i);
        if (!task || g_strcmp0(json_object_get_string_member_with_default(task, "date", NULL), date))
            continue;
        const char *id = json_object_get_string_member_with_default(task, "id", NULL);
        const char *text = json_object_get_string_member_with_default(task, "text", NULL);
        if (id && text) {
            gboolean done = json_object_get_boolean_member_with_default(task, "done", FALSE);
            gtk_flow_box_append(GTK_FLOW_BOX(flow), make_row(id, text, done));
        }
    }
}
