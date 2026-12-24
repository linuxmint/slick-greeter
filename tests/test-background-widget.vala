// SPDX-License-Identifier: GPL-3.0-or-later

private uint32 pixel (Gdk.Pixbuf image, int x, int y)
{
    assert (x >= 0 && x < image.width && y >= 0 && y < image.height);
    unowned uint8[] pixels = image.get_pixels ();
    int i = y * image.rowstride + x * image.n_channels;
    return ((uint32) pixels[i] << 24) | ((uint32) pixels[i + 1] << 16) |
           ((uint32) pixels[i + 2] << 8) | (image.has_alpha ? pixels[i + 3] : 255);
}

private uint32 background_pixel (Background bg)
{
    var surface = new Cairo.ImageSurface (Cairo.Format.ARGB32, 4, 2);
    bg.draw_full (new Cairo.Context (surface), Background.DrawFlags.NONE);
    return pixel (Gdk.pixbuf_get_from_surface (surface, 0, 0, 4, 2), 3, 1);
}

private void wait_for_background (Background bg, uint32 expected)
{
    // Both image decoding and the fade must finish before sampling the result.
    var deadline = Timeout.add_seconds (5, () => {
        error ("Timed out waiting for wallpaper pixel %08x", expected);
    });
    while (bg.alpha < 1.0 || background_pixel (bg) != expected)
        MainContext.default ().iteration (true);
    Source.remove (deadline);
}

private void write_wallpaper (string path, double green)
{
    var surface = new Cairo.ImageSurface (Cairo.Format.RGB24, 2, 1);
    var cr = new Cairo.Context (surface);
    cr.set_source_rgb (0, green, 1 - green);
    cr.paint ();
    var status = surface.write_to_png (path);
    assert (status == Cairo.Status.SUCCESS);
}

void test_background_widget ()
{
    unowned string[]? args = null;
    if (!Gtk.init_check (ref args))
    {
        Test.skip ("Run under Xvfb or a GTK display to exercise the wallpaper loader");
        return;
    }

    SlickGreeter.singleton = new SlickGreeter ();
    var settings = new Settings ("x.dm.slick-greeter");
    settings.set_boolean (UGSettings.KEY_BACKGROUND_STRETCH, true);
    settings.set_string (UGSettings.KEY_BACKGROUND_COLOR, "black");
    settings.set_string (UGSettings.KEY_BACKGROUND, "white");
    var window = new Gtk.OffscreenWindow ();
    var bg = new Background ();
    var monitors = new List<Monitor> ();
    monitors.append (new Monitor (0, 0, 4, 2));
    bg.set_monitors (monitors);
    window.add (bg);
    window.show_all ();
    bg.set_surface (new Cairo.ImageSurface (Cairo.Format.ARGB32, 1, 1));
    try
    {
        var dir = DirUtils.make_tmp ("slick-greeter-widget-XXXXXX");
        var path = Path.build_filename (dir, "wallpaper.png");
        bg.current_background = "#ff0000";
        wait_for_background (bg, 0xff0000ffU);
        ulong handler = bg.notify["alpha"].connect (() => {
            double opacity = background_pixel (bg) & 0xff;
            assert (Math.fabs (opacity - (255 - 127 * bg.alpha)) <= 2);
        });
        bg.current_background = "rgba(0,0,255,0.5)";
        wait_for_background (bg, 0x0000ff80);
        bg.disconnect (handler);

        write_wallpaper (path, 1);
        bg.current_background = path;
        wait_for_background (bg, 0x00ff00ff);

        monitors = new List<Monitor> ();
        monitors.append (new Monitor (0, 0, 2, 2));
        monitors.append (new Monitor (2, 0, 2, 2));
        bg.set_monitors (monitors);
        assert (background_pixel (bg) == 0x00ff00ff);

        write_wallpaper (path, 0);
        bg.current_background = path;
        wait_for_background (bg, 0x0000ffff);
        FileUtils.set_contents (path, "incomplete");
        bg.current_background = path;
        wait_for_background (bg, 0x000000ff);
        write_wallpaper (path, 1);
        bg.current_background = path;
        wait_for_background (bg, 0x00ff00ff);
        FileUtils.remove (path);
        DirUtils.remove (dir);
    }
    catch (FileError e)
    {
        error ("%s", e.message);
    }
    window.destroy ();
}

int main (string[] args)
{
    Environment.set_variable ("GSETTINGS_BACKEND", "memory", true);
    Test.init (ref args);
    Test.add_func ("/background/widget", test_background_widget);
    return Test.run ();
}
