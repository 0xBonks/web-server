# Assembly Web Server

## Syscall Overview

### Socket

|Syscall|rax|rdi|rsi|rdx|
|-|-|-|-|-|
|socket|41|Domain (2 = AF_INET)|Type (1 = SOCK_STREAM)|Protocol (0)|
|bind|49|sockfd ( aus socket)|**sockaddr_in** Struktur* |addrlen (16 Bytes)|
|listen|50|sockfd|backlog (z.B. 10)| - |
|accept|43|sockfd (Server)|0 (oder Client-Struktur)|0 (oder len)|
|read|0|client_fd (aus accept)|Buffer-Addresse|Buffer-Größe|
|write|1|client_fd|Buffer-Addresse|Länge der Daten|
|close|3|client_fd| - | - |
|fork|57| - | - | - |
