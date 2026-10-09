#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/socket.h>

static ssize_t (*real_write)(int fd, const void *buf, size_t count) = NULL;
static ssize_t (*real_send)(int fd, const void *buf, size_t len, int flags) = NULL;

static int transform_cmd(const char *in, size_t in_len, char *out, size_t out_max) {
    if (!in || in_len == 0) return 0;

    const char *p = in;
    if (*p == '/') p++;

    const char *ws = NULL;
    if (strncmp(p, "dispatch workspace ", 19) == 0) {
        ws = p + 19;
    } else if (strncmp(p, "dispatch focusworkspaceoncurrentmonitor ", 40) == 0) {
        ws = p + 40;
    } else if (strncmp(p, "dispatch togglespecialworkspace", 31) == 0) {
        return snprintf(out, out_max, "dispatch hl.dsp.workspace.toggle_special()\n");
    }

    if (ws) {
        if (strncmp(ws, "name:", 5) == 0) {
            ws += 5;
        }
        while (*ws == ' ') ws++;

        char ws_name[128] = {0};
        size_t i = 0;
        while (*ws && *ws != '\n' && *ws != '\r' && *ws != ' ' && i < sizeof(ws_name) - 1) {
            ws_name[i++] = *ws++;
        }
        ws_name[i] = '\0';

        if (ws_name[0] != '\0') {
            char *endptr = NULL;
            long num = strtol(ws_name, &endptr, 10);
            if (*endptr == '\0') {
                return snprintf(out, out_max, "dispatch hl.dsp.focus({workspace=%ld})\n", num);
            } else {
                return snprintf(out, out_max, "dispatch hl.dsp.focus({workspace=\"%s\"})\n", ws_name);
            }
        }
    }
    return 0;
}

ssize_t write(int fd, const void *buf, size_t count) {
    if (!real_write) real_write = dlsym(RTLD_NEXT, "write");
    if (buf && count > 0) {
        char transformed[512];
        int n = transform_cmd((const char *)buf, count, transformed, sizeof(transformed));
        if (n > 0) {
            return real_write(fd, transformed, n);
        }
    }
    return real_write(fd, buf, count);
}

ssize_t send(int fd, const void *buf, size_t len, int flags) {
    if (!real_send) real_send = dlsym(RTLD_NEXT, "send");
    if (buf && len > 0) {
        char transformed[512];
        int n = transform_cmd((const char *)buf, len, transformed, sizeof(transformed));
        if (n > 0) {
            return real_send(fd, transformed, n, flags);
        }
    }
    return real_send(fd, buf, len, flags);
}
