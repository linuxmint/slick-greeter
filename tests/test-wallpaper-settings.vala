// SPDX-License-Identifier: GPL-3.0-or-later

private void invalid_overrides ()
{
    var settings = new Settings ("x.dm.slick-greeter");
    string color = UGSettings.KEY_BACKGROUND_COLOR;
    string span = UGSettings.KEY_BACKGROUND_STRETCH;
    var default_color = settings.get_string (color);
    try
    {
        var dir = DirUtils.make_tmp ("slick-greeter-settings-XXXXXX");
        var path = Path.build_filename (dir, "slick-greeter.conf");
        settings.set_boolean (span, true);
        FileUtils.set_contents (path, "[Greeter]\nstretch-background-across-monitors=invalid\nbackground-color=#ff0000\n");
        Test.expect_message (null, LogLevelFlags.LEVEL_WARNING, "*Failed to apply stretch-background-across-monitors*");
        UGSettings.apply_conf_settings (path);
        Test.assert_expected_messages ();
        assert (!settings.get_boolean (span));
        assert (settings.get_string (color) == "#ff0000");

        FileUtils.set_contents (path, "[Greeter]\nbackground-color=\\invalid\n");
        Test.expect_message (null, LogLevelFlags.LEVEL_WARNING, "*Failed to apply background-color*");
        UGSettings.apply_conf_settings (path);
        Test.assert_expected_messages ();
        assert (settings.get_string (color) == default_color);

        settings.set_string (color, "#ff0000");
        settings.set_boolean (span, true);
        FileUtils.set_contents (path, "[Greeter\n");
        Test.expect_message (null, LogLevelFlags.LEVEL_WARNING, "*Error in apply_conf_settings*");
        UGSettings.apply_conf_settings (path);
        Test.assert_expected_messages ();
        assert (settings.get_string (color) == default_color);
        assert (!settings.get_boolean (span));
        FileUtils.remove (path);
        DirUtils.remove (dir);
    }
    catch (FileError e)
    {
        error ("%s", e.message);
    }
}

int main (string[] args)
{
    Environment.set_variable ("GSETTINGS_BACKEND", "memory", true);
    Test.init (ref args);
    Test.add_func ("/wallpaper-settings/invalid-overrides", invalid_overrides);
    return Test.run ();
}
