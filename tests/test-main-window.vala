
public class TestMainWindow : MainWindow
{
    public TestMainWindow ()
    {
        /* MainWindow already added a UserList, the tests push their own TestList */
        var default_list = stack.top ();
        if (default_list != null)
            default_list.destroy ();
    }

    public Background get_background ()
    {
        return get_child() as Background;
    }
}
