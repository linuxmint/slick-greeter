// SPDX-License-Identifier: GPL-3.0-or-later

private uint32 pixel (Gdk.Pixbuf image, int x, int y)
{
    assert (x >= 0 && x < image.width && y >= 0 && y < image.height);
    unowned uint8[] pixels = image.get_pixels ();
    int i = y * image.rowstride + x * image.n_channels;
    return ((uint32) pixels[i] << 24) | ((uint32) pixels[i + 1] << 16) |
           ((uint32) pixels[i + 2] << 8) | (image.has_alpha ? pixels[i + 3] : 255);
}

private void fit_monitors ()
{
    var source = new Gdk.Pixbuf (Gdk.Colorspace.RGB, false, 8, 4, 2);
    source.fill (0x00ff00ff);
    var color = Gdk.RGBA ();
    color.parse ("#123456");
    var fit = new BackgroundFit (source, color);
    assert (fit.render (4, 2) == source);
    var scaled = fit.render (8, 4);
    assert (scaled.width == 8 && scaled.height == 4);
    assert (pixel (scaled, 7, 3) == 0x00ff00ff);

    // Scale up to 8x4, leaving one row above and two below.
    var wide = fit.render (8, 7);
    assert (wide.width == 8 && wide.height == 7);
    assert (pixel (wide, 0, 0) == 0x123456ff);
    assert (pixel (wide, 0, 1) == 0x00ff00ff);
    assert (pixel (wide, 7, 4) == 0x00ff00ff);
    assert (pixel (wide, 7, 5) == 0x123456ff);

    // Scale down for a second monitor with a different aspect ratio.
    var strip = fit.render (6, 1);
    assert (pixel (strip, 1, 0) == 0x123456ff);
    assert (pixel (strip, 2, 0) == 0x00ff00ff);
    assert (pixel (strip, 3, 0) == 0x00ff00ff);
    assert (pixel (strip, 4, 0) == 0x123456ff);
}

private void fit_hidpi ()
{
    var source = new Gdk.Pixbuf (Gdk.Colorspace.RGB, false, 8, 4, 2);
    source.fill (0x000000ff);
    new Gdk.Pixbuf.subpixbuf (source, 1, 0, 1, 2).fill (0xffffffffU);
    var color = Gdk.RGBA ();
    color.parse ("#123456");
    var fit = new BackgroundFit (source, color);
    assert (fit.render (2, 1, 2) == source);
    var padded = fit.render (2, 2, 2);
    assert (padded.width == 4 && padded.height == 4);
    assert (pixel (padded, 1, 0) == 0x123456ff);
    assert (pixel (padded, 1, 1) == 0xffffffffU);
    assert (pixel (padded, 2, 1) == 0x000000ff);
}

private void fit_portrait_edges ()
{
    // Distinct corners catch cropping or shifting the source during downscaling.
    var source = new Gdk.Pixbuf (Gdk.Colorspace.RGB, false, 8, 8, 16);
    source.fill (0x00ff00ff);
    new Gdk.Pixbuf.subpixbuf (source, 0, 0, 4, 4).fill (0xff0000ffU);
    new Gdk.Pixbuf.subpixbuf (source, 4, 12, 4, 4).fill (0x0000ffff);
    var color = Gdk.RGBA ();
    color.parse ("black");
    var result = new BackgroundFit (source, color).render (9, 8);
    assert (pixel (result, 1, 0) == 0x000000ff);
    assert (pixel (result, 2, 0) == 0xff0000ffU);
    assert (pixel (result, 5, 7) == 0x0000ffff);
    assert (pixel (result, 6, 7) == 0x000000ff);
}

private void fit_orientation ()
{
    var source = new Gdk.Pixbuf (Gdk.Colorspace.RGB, false, 8, 4, 2);
    source.fill (0x00ff00ff);
    new Gdk.Pixbuf.subpixbuf (source, 0, 0, 1, 2).fill (0x0000ffff);
    source.set_option ("orientation", "6");
    var color = Gdk.RGBA ();
    color.parse ("black");
    var portrait = new BackgroundFit (source, color).render (2, 4);
    assert (pixel (portrait, 0, 0) == 0x0000ffff);
    assert (pixel (portrait, 1, 3) == 0x00ff00ff);
}

private void fit_thin_image ()
{
    var source = new Gdk.Pixbuf (Gdk.Colorspace.RGB, false, 8, 1, 100);
    source.fill (0x00ff00ff);
    var color = Gdk.RGBA ();
    color.parse ("black");
    var result = new BackgroundFit (source, color).render (5, 5);
    assert (pixel (result, 1, 0) == 0x000000ff);
    assert (pixel (result, 2, 0) == 0x00ff00ff);
    assert (pixel (result, 2, 4) == 0x00ff00ff);
    assert (pixel (result, 3, 4) == 0x000000ff);
}

private void fit_transparency ()
{
    var source = new Gdk.Pixbuf (Gdk.Colorspace.RGB, true, 8, 2, 2);
    source.fill (0x00000000);
    new Gdk.Pixbuf.subpixbuf (source, 1, 0, 1, 2).fill (0x00ff00ff);
    var color = Gdk.RGBA ();
    color.parse ("rgba(18,52,86,0.5)");
    var fit = new BackgroundFit (source, color);
    assert (pixel (fit.render (2, 2), 0, 0) == 0x12345680);
    var result = fit.render (4, 2);
    assert (pixel (result, 0, 0) == 0x12345680);
    assert (pixel (result, 1, 0) == 0x12345680);
    assert (pixel (result, 2, 0) == 0x00ff00ff);
}

private void fit_settings ()
{
    var settings = new Settings ("x.dm.slick-greeter");
    string key = UGSettings.KEY_BACKGROUND_FIT;
    assert (!settings.get_boolean (key));
    try
    {
        var dir = DirUtils.make_tmp ("slick-greeter-test-XXXXXX");
        var path = Path.build_filename (dir, "slick-greeter.conf");
        FileUtils.set_contents (path, "[Greeter]\nbackground-fit=true\n");
        UGSettings.apply_conf_settings (path);
        assert (UGSettings.safe_get_boolean (key, false));

        FileUtils.set_contents (path, "[Greeter]\nbackground-fit=false\n");
        UGSettings.apply_conf_settings (path);
        assert (!settings.get_boolean (key));

        settings.set_boolean (key, true);
        Test.expect_message (null, LogLevelFlags.LEVEL_WARNING, "*Failed to apply background-fit*");
        FileUtils.set_contents (path, "[Greeter]\nbackground-fit=invalid\n");
        UGSettings.apply_conf_settings (path);
        Test.assert_expected_messages ();
        assert (!settings.get_boolean (key));

        settings.set_boolean (key, true);
        Test.expect_message (null, LogLevelFlags.LEVEL_WARNING, "*Error in apply_conf_settings*");
        FileUtils.set_contents (path, "[Greeter\n");
        UGSettings.apply_conf_settings (path);
        Test.assert_expected_messages ();
        assert (!settings.get_boolean (key));

        FileUtils.remove (path);
        DirUtils.remove (dir);
        settings.set_boolean (key, true);
        UGSettings.apply_conf_settings (path);
        assert (!settings.get_boolean (key));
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
    Test.add_func ("/background-fit/settings", fit_settings);
    Test.add_func ("/background-fit/monitors", fit_monitors);
    Test.add_func ("/background-fit/hidpi", fit_hidpi);
    Test.add_func ("/background-fit/portrait-edges", fit_portrait_edges);
    Test.add_func ("/background-fit/orientation", fit_orientation);
    Test.add_func ("/background-fit/thin-image", fit_thin_image);
    Test.add_func ("/background-fit/transparency", fit_transparency);
    return Test.run ();
}
