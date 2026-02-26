blueprint_compiler = find_program('blueprint-compiler')

blueprints = custom_target(
  'blueprints',
  input: files('window.blp'),
  output: '.',
  command: [
    blueprint_compiler,
    'batch-compile',
    '@OUTPUT@',
    '@CURRENT_SOURCE_DIR@',
    '@INPUT@',
  ],
)

sources = files(
  'main.vala',
  'application.vala',
  'window.vala',
)

resources = gnome.compile_resources(
  'hello-gtk-vala-resources',
  'hello-gtk-vala.gresource.xml',
  dependencies: blueprints,
  c_name: 'hello_gtk_vala',
)

app = executable(
  'hello-gtk-vala',
  sources,
  resources,
  dependencies: [
    dependency('glib-2.0', version: '>= 2.76'),
    dependency('gtk4', version: '>= 4.12'),
    dependency('libadwaita-1', version: '>= 1.4'),
  ],
  install: true,
)

# Compile GSettings schemas locally for uninstalled runs
compiled_schemas = custom_target(
  'compile-local-schemas',
  output: 'gschemas.compiled',
  command: [
    find_program('glib-compile-schemas'),
    '--targetdir=@OUTDIR@',
    meson.project_source_root() / 'data',
  ],
)

run_env = environment()
run_env.set('GSETTINGS_SCHEMA_DIR', meson.current_build_dir())

run_target('run',
  command: [app],
  depends: [compiled_schemas],
  env: run_env,
)
