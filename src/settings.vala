/* -*- Mode: Vala; indent-tabs-mode: nil; tab-width: 4 -*-
 *
 * Copyright (C) 2011,2012 Canonical Ltd
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License version 3 as
 * published by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * Authors: Robert Ancell <robert.ancell@canonical.com>
 *          Michael Terry <michael.terry@canonical.com>
 */

public class UGSettings
{
    public const string KEY_BACKGROUND = "background";
    public const string KEY_BACKGROUND_COLOR = "background-color";
    public const string KEY_BACKGROUND_FIT = "background-fit";
    public const string KEY_BACKGROUND_STRETCH = "stretch-background-across-monitors";
    public const string KEY_DRAW_USER_BACKGROUNDS = "draw-user-backgrounds";
    public const string KEY_DRAW_GRID = "draw-grid";
    public const string KEY_SHOW_HOSTNAME = "show-hostname";
    public const string KEY_SHOW_POWER = "show-power";
    public const string KEY_SHOW_A11Y = "show-a11y";
    public const string KEY_SHOW_CLOCK = "show-clock";
    public const string KEY_SHOW_KEYBOARD = "show-keyboard";
    public const string KEY_SHOW_QUIT = "show-quit";
    public const string KEY_LOGO = "logo";
    public const string KEY_OTHER_MONITORS_LOGO = "other-monitors-logo";
    public const string KEY_THEME_NAME = "theme-name";
    public const string KEY_ICON_THEME_NAME = "icon-theme-name";
    public const string KEY_CURSOR_THEME_NAME = "cursor-theme-name";
    public const string KEY_CURSOR_THEME_SIZE = "cursor-theme-size";
    public const string KEY_FONT_NAME = "font-name";
    public const string KEY_XFT_ANTIALIAS = "xft-antialias";
    public const string KEY_XFT_DPI = "xft-dpi";
    public const string KEY_XFT_HINTSTYLE = "xft-hintstyle";
    public const string KEY_XFT_RGBA = "xft-rgba";
    public const string KEY_ONSCREEN_KEYBOARD = "onscreen-keyboard";
    public const string KEY_HIGH_CONTRAST = "high-contrast";
    public const string KEY_SCREEN_READER = "screen-reader";
    public const string KEY_PLAY_READY_SOUND = "play-ready-sound";
    public const string KEY_HIDDEN_USERS = "hidden-users";
    public const string KEY_GROUP_FILTER = "group-filter";
    public const string KEY_ENABLE_HIDPI = "enable-hidpi";
    public const string KEY_ACTIVATE_NUMLOCK = "activate-numlock";
    public const string KEY_ONLY_ON_MONITOR = "only-on-monitor";
    public const string KEY_CLOCK_FORMAT = "clock-format";
    public const string KEY_ONSCREEN_KEYBOARD_LAYOUT = "onscreen-keyboard-layout";
    public const string KEY_CONTENT_ALIGN = "content-align";

    public static bool get_boolean (string key)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.get_boolean (key);
    }

    /* LP: 1006497 - utility function to make sure we have the key before trying to read it (which will segfault if the key isn't there) */
    public static bool safe_get_boolean (string key, bool default)
    {
        var gsettings = new Settings (SCHEMA);
        SettingsSchema schema = gsettings.settings_schema;
        string[] keys = schema.list_keys ();
        foreach (var k in keys)
            if (k == key)
                return gsettings.get_boolean (key);

        /* key not in child list */
        return default;
    }

    public static int get_integer (string key)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.get_int (key);
    }

    public static double get_double (string key)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.get_double (key);
    }

    public static string get_string (string key)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.get_string (key);
    }

    /* Size of the default font-name ("Ubuntu 11"). Sizes passed to get_font ()
     * are the ones used with that default. */
    private const double DEFAULT_FONT_SIZE = 11.0;

    /* Returns the family of font-name, scaled so that it keeps the same
     * proportion to font-name that 'size' has to the default font. With the
     * default font-name this is "Ubuntu <size>", as the greeter always used. */
    public static Pango.FontDescription get_font (double size, Pango.Weight weight = Pango.Weight.NORMAL)
    {
        var base_font = Pango.FontDescription.from_string (get_string (KEY_FONT_NAME));

        var family = base_font.get_family ();
        if (family == null || family == "")
            family = "Ubuntu";

        var base_size = DEFAULT_FONT_SIZE;
        if (base_font.get_size () > 0 && !base_font.get_size_is_absolute ())
            base_size = (double) base_font.get_size () / Pango.SCALE;

        var font = new Pango.FontDescription ();
        font.set_family (family);
        font.set_weight (weight);
        font.set_size ((int) Math.round (size * base_size / DEFAULT_FONT_SIZE * Pango.SCALE));
        return font;
    }

    /* CSS declarations for get_font (), for widgets styled through CSS providers. */
    public static string get_font_css (double size, Pango.Weight weight = Pango.Weight.NORMAL)
    {
        var font = get_font (size, weight);
        return "font-family: \"%s\"; font-size: %spt; font-weight: %d;".printf (font.get_family (), (font.get_size () / (double) Pango.SCALE).to_string (), (int) weight);
    }

    public static bool set_boolean (string key, bool value)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.set_boolean (key, value);
    }

    public static string[] get_strv (string key)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.get_strv (key);
    }

    public static bool set_strv (string key, string[] value)
    {
        var gsettings = new Settings (SCHEMA);
        return gsettings.set_strv (key, value);
    }

    public static void apply_conf_settings (string path = "/etc/lightdm/slick-greeter.conf")
    {
        var gsettings = new Settings (SCHEMA);
        try {
            var keyfile = new KeyFile ();

            if (FileUtils.test (path, FileTest.EXISTS))
            {
                keyfile.load_from_file (path, KeyFileFlags.NONE);
            }

            var string_keys = new List<string> ();
            string_keys.append (KEY_BACKGROUND);
            string_keys.append (KEY_BACKGROUND_COLOR);
            string_keys.append (KEY_LOGO);
            string_keys.append (KEY_OTHER_MONITORS_LOGO);
            string_keys.append (KEY_THEME_NAME);
            string_keys.append (KEY_ICON_THEME_NAME);
            string_keys.append (KEY_CURSOR_THEME_NAME);
            string_keys.append (KEY_FONT_NAME);
            string_keys.append (KEY_PLAY_READY_SOUND);
            string_keys.append (KEY_XFT_HINTSTYLE);
            string_keys.append (KEY_XFT_RGBA);
            string_keys.append (KEY_ENABLE_HIDPI);
            string_keys.append (KEY_ONLY_ON_MONITOR);
            string_keys.append (KEY_CLOCK_FORMAT);
            string_keys.append (KEY_ONSCREEN_KEYBOARD_LAYOUT);
            string_keys.append (KEY_CONTENT_ALIGN);

            var bool_keys = new List<string> ();
            if (gsettings.settings_schema.has_key (KEY_BACKGROUND_FIT))
                bool_keys.append (KEY_BACKGROUND_FIT);
            bool_keys.append (KEY_DRAW_USER_BACKGROUNDS);
            bool_keys.append (KEY_BACKGROUND_STRETCH);
            bool_keys.append (KEY_DRAW_GRID);
            bool_keys.append (KEY_SHOW_HOSTNAME);
            bool_keys.append (KEY_SHOW_POWER);
            bool_keys.append (KEY_SHOW_A11Y);
            bool_keys.append (KEY_SHOW_CLOCK);
            bool_keys.append (KEY_SHOW_KEYBOARD);
            bool_keys.append (KEY_SHOW_QUIT);
            bool_keys.append (KEY_XFT_ANTIALIAS);
            bool_keys.append (KEY_ACTIVATE_NUMLOCK);

            var int_keys = new List<string> ();
            int_keys.append (KEY_CURSOR_THEME_SIZE);

            var double_keys = new List<string> ();
            double_keys.append (KEY_XFT_DPI);

            var strv_keys = new List<string> ();
            strv_keys.append (KEY_HIDDEN_USERS);
            strv_keys.append (KEY_GROUP_FILTER);

            foreach (string key in string_keys)
            {
                if (keyfile.has_group (GROUP_NAME) && keyfile.has_key (GROUP_NAME, key)) {
                    try {
                        var value = keyfile.get_string (GROUP_NAME, key);
                        debug ("Overriding dconf setting for %s with %s", key, value);
                        gsettings.set_string (key, value);
                        }
                    catch (Error e) {
                        warning ("Failed to apply %s from configuration file: %s", key, e.message);
                    }
                }
                else {
                    gsettings.reset(key);
                    debug ("Resetting dconf setting for %s to default", key);
                }
            }

            foreach (string key in bool_keys)
            {
                if (keyfile.has_group (GROUP_NAME) && keyfile.has_key (GROUP_NAME, key)) {
                    try {
                        var value = keyfile.get_boolean (GROUP_NAME, key);
                        debug ("Overriding dconf setting for %s", key);
                        gsettings.set_boolean (key, value);
                    }
                    catch (Error e) {
                        warning ("Failed to apply %s from configuration file: %s", key, e.message);
                        if (key == KEY_BACKGROUND_FIT)
                            gsettings.reset (key);
                    }
                }
                else {
                    gsettings.reset(key);
                    debug ("Resetting dconf setting for %s to default", key);
                }
            }

            foreach (string key in int_keys)
            {
                if (keyfile.has_group (GROUP_NAME) && keyfile.has_key (GROUP_NAME, key)) {
                    try {
                        var value = keyfile.get_integer (GROUP_NAME, key);
                        debug ("Overriding dconf setting for %s with %d", key, value);
                        gsettings.set_int (key, value);
                    }
                    catch (Error e) {
                        warning ("Failed to apply %s from configuration file: %s", key, e.message);
                    }
                }
                else {
                    gsettings.reset(key);
                    debug ("Resetting dconf setting for %s to default", key);
                }
            }

            foreach (string key in double_keys)
            {
                if (keyfile.has_group (GROUP_NAME) && keyfile.has_key (GROUP_NAME, key)) {
                    try {
                        var value = keyfile.get_double (GROUP_NAME, key);
                        debug ("Overriding dconf setting for %s with %f", key, value);
                        gsettings.set_double (key, value);
                    }
                    catch (Error e) {
                        warning ("Failed to apply %s from configuration file: %s", key, e.message);
                    }
                }
                else {
                    gsettings.reset(key);
                    debug ("Resetting dconf setting for %s to default", key);
                }
            }

            foreach (string key in strv_keys)
            {
                if (keyfile.has_group (GROUP_NAME) && keyfile.has_key (GROUP_NAME, key)) {
                    try {
                        var value = keyfile.get_string_list (GROUP_NAME, key);
                        debug ("Overriding dconf setting for %s", key);
                        gsettings.set_strv (key, value);
                    }
                    catch (Error e) {
                        warning ("Failed to apply %s from configuration file: %s", key, e.message);
                    }
                }
                else {
                    gsettings.reset(key);
                    debug ("Resetting dconf setting for %s to default", key);
                }
            }
        }
        catch (Error e) {
            warning ("Error in apply_conf_settings (): %s", e.message);
            if (gsettings.settings_schema.has_key (KEY_BACKGROUND_FIT))
                gsettings.reset (KEY_BACKGROUND_FIT);
        }
    }
    private const string SCHEMA = "x.dm.slick-greeter";
    private const string GROUP_NAME = "Greeter";
}
