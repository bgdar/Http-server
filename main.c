#include "netdb.h"
#include <asm-generic/socket.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

#define RESLENGTH 10000

int main() {

  // ubuat socket untuk komunikasi
  int fd = socket(AF_INET, SOCK_STREAM, 0);

  if (fd < 0) {
    printf("Socket Error \n");
    exit(-1);
  }

  int yes = 1;

  setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof yes);

  struct addrinfo hint, *res;
  // atur socket
  hint.ai_family = AF_INET;
  hint.ai_socktype = SOCK_STREAM;
  hint.ai_flags = AI_PASSIVE;

  getaddrinfo(NULL, "8000", &hint, &res);

  int bind_result = bind(fd, res->ai_addr, res->ai_addrlen);
  if (bind_result < 0) {
    printf("BInd error : %d", bind_result);
    exit(-1);
  }
  printf(" hasil bind : %d \n", bind_result);

  // dengarkan coneksi yang masuk
  int listent_result = listen(fd, 20);

  if (listent_result < -1) {
    printf("gagal mendengarkan : %d", listent_result);
    exit(-1);
  }

  struct sockaddr_storage their_addr;
  socklen_t addr_size;

  int new_fd = accept(fd, (struct sockaddr *)&their_addr, &addr_size);

  // while (1) {
  //
  //   printf("menunngu request ....");
  //
  //
  //   send(fd, "asa", size_t n, 0);
  //
  //   sleep(1); // tidur 1 detink
  // }

  int max_length = 1000;
  char received_request[max_length];

  // atur memeori
  memset(received_request, 0, max_length);

  while (1) {

    int num_byte = recv(new_fd, received_request, max_length, 0);

    // perror("reception eroro : "); // status info

    // ambil informasi clint
    // for (int i = 0; i < max_length; i++) {
    //   putchar(received_request[i]);
    // }
    //

    // cek Method yang di terima
    if (strcmp(received_request, "GET")) {
      printf("Get Method");

      // kirim request je ckient

      // kirim Header
      char *status_line = "HTTP/1.1 200 OK\r\n";
      int send_bytes = send(new_fd, status_line, strlen(status_line), 0);
      printf("send bytes status_line %d\n", send_bytes);

      char *header = "Content-Type: text/html\r\n\r\n";
      send_bytes = send(new_fd, header, strlen(header), 0);
      printf("send bytes header %d\n", header);
      "Content-Length : 10\r\n";

      // char *example_response = "<html><body><h1> test
      // </h1></body></html>\r\n"; send_bytes = send(new_fd, example_response,
      // strlen(example_response), 0); printf("send bytes header %d\n",
      // example_response);

      // looping untuk membaca file html
      FILE *index_file = fopen("web.html", "r");
      char c;
      while ((c = getc(index_file)) != EOF) { // sampai akhir alias sampai EOF

        // &c : pasting caracter dari file untuk di kirirm
        send_bytes = send(new_fd, &c, 1, 0);
      }

      // char response[RESLENGTH];
      // int send_bytes  = send(new_fd, const void *buf, size_t n, int flags)

    } else {

      printf("Other Requesu from client");

      // tutup koneksi dan file
      close(new_fd);
      close(fd);
      exit(-1);
    }

    sleep(1);
  }

  return EXIT_SUCCESS;
}
