
public class TestList : UserList
{
    public bool manual_pam_mode = false;
    public int auth_start_count = 0;

    public TestList (Background bg, MenuBar mb)
    {
        Object (background: bg, menubar: mb);
    }

    public uint num_entries ()
    {
        return entries.length();
    }

    public bool is_scrolling ()
    {
        return mode == Mode.SCROLLING;
    }

    protected override void test_start_authentication ()
    {
        auth_start_count++;
        if (manual_pam_mode)
        {
            test_username = null;
            test_is_authenticated = false;
            return;
        }
        base.test_start_authentication ();
    }

    public void emit_message (string text, LightDM.MessageType type)
    {
        show_message_cb (text, type);
    }

    public void emit_prompt (string text, LightDM.PromptType type)
    {
        show_prompt_cb (text, type);
    }

    public void emit_auth_complete (bool authenticated)
    {
        test_is_authenticated = authenticated;
        authentication_complete_cb ();
    }

    public void respond_prompts (string[] responses)
    {
        selected_entry.respond (responses);
    }

    public void click_login_button ()
    {
        selected_entry.login ();
    }
}