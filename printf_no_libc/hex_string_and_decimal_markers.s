  .intel_syntax noprefix
.global _start
_start:

# no need to copy to stack unless in need to modify it
mov rax, qword ptr [rsp+16]
xor r14d, r14d
xor r13d, r13d
sub rsp, 1024
xor rbx, rbx
mov rdx, rsp


# define length
xor rcx, rcx

loop:
mov bl, byte ptr [rax]
cmp bl, 0
je done

cmp bl, '\\'
je new_line

cmp bl, '%'
mov r14, qword ptr [rsp+1024+24+r13]
je dec_marker_check

escape_char:
mov byte ptr [rdx], bl

loop_continue:
inc rdx
inc rcx
inc rax
jmp loop


new_line:
inc rax
mov bl, byte ptr [rax]
cmp bl, 'n'
jne hex_escape_check
mov byte ptr [rdx], 10
jmp loop_continue


hex_escape_check:
cmp bl, 'x'
jne escape_char
push r14
xor r14d, r14d

xor esi, esi
xor edi, edi

hex_parse:
cmp sil, 2
je hex_complete
inc rax
inc sil
mov bl, byte ptr [rax]
sub bl, '0'
hex_loop:
cmp bl, r14b
je put_nibble_in_byte
inc r14b
cmp r14b, 9
ja hex_char
jmp hex_loop

hex_char:
add bl, '0'
sub bl, 'A'
add bl, 10

put_nibble_in_byte:
xor r14d, r14d
or dil, bl
cmp sil, 1
jne hex_parse
shl dil, 4
jmp hex_parse

hex_complete:
mov bl, dil
pop r14
jmp escape_char


dec_marker_check:
inc rax
mov bl, byte ptr [rax]
cmp bl, 'd'
jne percent
mov rdi, r14 # word ptr [rsp+1024+24+r13]
add r13, 8
push rax
push rcx
push rdx
call atoi
# now the integer lives in rax
mov rdi, rax
pop rdx
mov rsi, rdx

push rdx
call itoa
# now in rax we have the numbers of bytes written
pop rdx
add rdx, rax
#dec rdx
pop rcx
add rcx, rax
#dec rcx
pop rax
inc rax
#dec rdx # since it will increment again for all cases in loop_continue
jmp loop


percent:
cmp bl, '%'
jne str_marker_check
mov byte ptr [rdx], 0x25
jmp loop_continue


str_marker_check:
cmp bl, 's'
jne done
# bl can be used
# rdx buff same
# rcx count same
length_loop:
mov bl, byte ptr [r14]

cmp bl, 0

jne continue
inc rax
add r13, 8
jmp loop

continue:
mov byte ptr [rdx], bl
inc rdx
inc rcx
inc r14
jmp length_loop


done:

# call write
mov rax, 1
mov rsi, rsp
mov rdi, 1 # stdout fd


mov rdx, rcx
syscall

add rsp, 1024
xor rdi, rdi
mov rax, 60
syscall
