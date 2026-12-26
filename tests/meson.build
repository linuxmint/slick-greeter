test_sources = slick_greeter_common_sources + files(
    'test.vala',
    'test-list.vala',
    'test-main-window.vala',
    'menubar.vala',
    'slick-greeter.vala',
)

slick_greeter_test = executable(
    'slick-greeter-test',
    test_sources,
    dependencies: dependencies,
    include_directories: config_h_dir,
    c_args: c_args,
    vala_args: vala_args,
)

xvfb_run = find_program('xvfb-run', required: false)
test_env = {
    'GDK_BACKEND': 'x11',
    'UBUNTU_MENUPROXY': '0',
    'top_srcdir': meson.project_source_root(),
}

if xvfb_run.found()
    test(
        'slick-greeter-test',
        xvfb_run,
        args: ['-a', slick_greeter_test],
        env: test_env,
        timeout: 120,
    )
else
    test(
        'slick-greeter-test',
        slick_greeter_test,
        env: test_env,
        timeout: 120,
    )
endif
