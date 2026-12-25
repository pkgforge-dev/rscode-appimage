# Troubleshooting

## `No GPU adapter found that can configure the display surface`

RSCode needs a GPU or render node to create its window. The bundled debloated
Mesa packages do not include the LLVM-based `llvmpipe` software rasterizer, so
the AppImage cannot start on GPU-less systems such as headless VMs or Xvfb
sessions.

**Fix:** run the AppImage on a system with a working GPU driver and render node
(for example `/dev/dri/renderD128`), or use the host's graphics stack instead of
the bundled Mesa packages.
