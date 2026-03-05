.intel_syntax noprefix
.section .data
response: .ascii "HTTP/1.0 200 OK\r\n\r\n"
	response_len = . - response
.section .text
.global _start
_start:
	# socket
	mov rax, 41
	mov rdi, 2
	mov rsi, 1
	mov rdx, 0
	syscall

	# sockfd in rdi speichern
	mov r12, rax

	sub rsp, 2048

	mov word ptr [rsp], 2
	mov word ptr [rsp+2], 0x5000
	mov dword ptr [rsp+4], 0
	mov qword ptr [rsp+8], 0

	# bind
	mov rax, 49
	mov rdi, r12
	mov rsi, rsp
	mov rdx, 16
	syscall

	# listen
	mov rax, 50
	mov rdi, r12
	xor rsi, rsi
	syscall

iterate_requests:
	# accept
	mov rax, 43
	mov rdi, r12
	xor rsi, rsi
	xor rdx, rdx
	syscall

	mov r8, rax

	# fork (concurrent)
	mov rax, 57
	syscall

	# prüfen ob child oder nicht
	cmp rax, 0
	jl error
	je spawn
	
	mov rax, 3
	mov rdi, r8
	syscall

	# Vater -> iterate_requests
	jmp iterate_requests

spawn:
	mov rax, 3
	mov rdi, r12
	syscall

	# read
	mov rax, 0
	mov rdi, r8
	mov rsi, rsp
	mov rdx, 1024
	syscall

	# Get oder Post
	cmp rax, 0
	jle close_client

	mov r13, rax

	mov eax, dword ptr [rsp]
	cmp eax, 0x20544547
	je handle_get

	cmp eax, 0x54534F50
	je handle_post

	jmp close_client

handle_get:
	# path cleanup
	lea rdi, [rsp + 4]
	mov rbx, rdi

get_find_space:
	cmp byte ptr [rbx], ' '
	je get_found_space
	inc rbx
	jmp get_find_space

get_found_space:
	mov byte ptr [rbx], 0

	# open
	mov rax, 2
	mov rsi, 0
	syscall

	# file-fd
	mov r9, rax

	# read the file
	mov rax, 0
	mov rdi, r9
	lea rsi, [rsp + 1024]
	mov rdx, 1024
	syscall

	# byte count
	mov r10, rax
	
	# close file
	mov rax, 3
	mov rdi, r9
	syscall

	# http write
	mov rax, 1
	mov rdi, r8
	lea rsi, [rip + response]
	mov rdx, response_len
	syscall

	# write
	mov rax, 1
	mov rdi, r8
	lea rsi, [rsp + 1024]
	mov rdx, r10
	syscall

	jmp close_client

handle_post:
	lea rdi, [rsp + 5]
	mov rbx, rdi

post_find_space:
	cmp byte ptr [rbx], ' '
	je post_found_space
	inc rbx
	jmp post_find_space

post_found_space:
	mov byte ptr [rbx], 0

find_body:
	mov eax, dword ptr [rbx]
	cmp eax, 0x0A0D0A0D
	je body_found
	inc rbx
	jmp find_body

body_found:
	add rbx, 4
	
	mov rcx, rbx
	sub rcx, rsp

	mov r14, r13
	sub r14, rcx

	mov rax, 2
	mov rsi, 65
	mov rdx, 0x1FF
	syscall

	mov r9, rax

	mov rax, 1
	mov rdi, r9
	mov rsi, rbx
	mov rdx, r14
	syscall

	mov rax, 3
	mov rdi, r9
	syscall

	mov rax, 1
	mov rdi, r8
	lea rsi, [rip + response]
	mov rdx, response_len
	syscall

	jmp close_client

close_client:
	# close fd
	mov rax, 3
	mov rdi, r8
	syscall
	
	# exit
	mov rax, 60
	mov rdi, 0
	syscall

error:
	mov rax, 60
	mov rdi, 1
	syscall
