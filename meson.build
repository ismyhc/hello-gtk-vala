project(
  'hello-gtk-vala',
  ['vala', 'c'],
  version: '0.1.0',
  meson_version: '>= 0.62.0',
  default_options: [
    'warning_level=2',
  ],
)

i18n = import('i18n')
gnome = import('gnome')

# Dependencies
dependency('glib-2.0', version: '>= 2.76')
dependency('gtk4', version: '>= 4.12')
dependency('libadwaita-1', version: '>= 1.4')

# Project-wide variables
app_id = 'com.example.HelloGtkVala'
gettext_package = meson.project_name()

add_project_arguments(
  '-DGETTEXT_PACKAGE="@0@"'.format(gettext_package),
  language: 'c',
)

subdir('src')
subdir('data')
subdir('po')

gnome.post_install(
  glib_compile_schemas: true,
  gtk_update_icon_cache: true,
  update_desktop_database: true,
)
