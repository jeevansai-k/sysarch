#include <gtk/gtk.h>

#include "my_application.h"

int main(int argc, char** argv) {
  // Prefer X11 (XWayland) and fall back to Wayland only when no X server is
  // available. Flutter's native Wayland renderer stops producing frames after
  // the first one on some compositors (seen on COSMIC with hybrid
  // Intel/NVIDIA graphics: the window freezes on its first frame). Through
  // XWayland the app renders normally. An explicit GDK_BACKEND set by the
  // user still wins, because GDK applies it on top of this list.
  gdk_set_allowed_backends("x11,wayland");

  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
