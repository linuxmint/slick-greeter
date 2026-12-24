// SPDX-License-Identifier: GPL-3.0-or-later

// Keep the real widget and loader independent of the login session in this test.
public const int grid_size = 40;
private int get_grid_offset (int size) { return (size % grid_size) / 2; }
public class DashBox : Object { public signal void transition_complete (); }
public class SlickGreeter
{
    public static SlickGreeter singleton;
    public bool test_mode = true;
}
