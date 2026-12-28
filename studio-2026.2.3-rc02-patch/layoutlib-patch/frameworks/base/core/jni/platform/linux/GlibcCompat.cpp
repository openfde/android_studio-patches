#include <arpa/inet.h>
#include <cerrno>
#include <cstddef>
#include <sys/socket.h>

extern "C" const char* __inet_ntop_chk(int af, const void* src, char* dst,
                                        socklen_t size, size_t dst_size) {
    if (size > dst_size) {
        errno = ENOSPC;
        return nullptr;
    }
    return inet_ntop(af, src, dst, size);
}
