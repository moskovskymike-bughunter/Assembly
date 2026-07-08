.intel_syntax noprefix
.global atoi_digit
.global atoi
.global itoa
.global itoa_digit
.global _start


/*_start:
###prog_body###

xor eax, eax
mov al, byte ptr [rsp]
sub al, 1 # args count minus program name

xor ebx, ebx
mov bl, 1
xor r12, r12
xor r13, r13
mov r13b, 2 # offset
#xor rcx, rcx # xoring value before saving with push/pop

fetch_args:
cmp bl, al
jg convert_itoa

# we need to double the offset, cause first argv starts at [rsp+16] not at [rsp+8]
mov rdi, qword ptr [rsp+8*r13]
push rax
#xor rcx, rcx # or cleaning garbage in rcx each time returning from atoi
#push rcx # version 1
call atoi
#pop rcx
add r12, rax
pop rax
inc bl
inc r13b
jmp fetch_args


convert_itoa:
mov rdi, r12
sub rsp, 256
mov rsi, rsp
call itoa

mov rdx, rax
mov rax, 1
mov rdi, 1
mov rsi, rsp
syscall

add rsp, 256

jmp quit*/

###atoi_func###


atoi_digit:
xor rax, rax
mov al, byte ptr [rdi]
sub al, 0x30
ret

atoi:
push r12
push r13
push rbx

xor eax, eax
xor ebx, ebx
xor r12d, r12d

# positive multiplier
mov r13, 1

# negative '-' comparison
cmp byte ptr [rdi], 0x2d
jne prepare_end_char # erroneous version contained jne check_end_char leaving' rcx with 9
                     # -> cmp 9, 9 w/ sum_total 0
inc rdi
mov r13, -1

prepare_end_char:
mov bl, byte ptr [rdi]
sub bl, 0x30
xor ecx, ecx

check_end_char:
cmp bl, cl
je string_iteration_loop
cmp cl, 9
ja sum_total
inc cl
jmp check_end_char

string_iteration_loop:
push rdi
call atoi_digit
pop rdi
imul r12, 10
add r12, rax
inc rdi
jmp prepare_end_char

sum_total:
mov rax, r12
imul rax, r13

pop rbx
pop r13
pop r12
ret



###itoa_func###

itoa_digit:
xor eax, eax
mov al, dil
add al, 0x30 # '0' to convert
ret



itoa:
push r13
push r12
xor r13d, r13d
xor r12d, r12d
xor edx, edx


cmp rdi, 0
jge non_negative
mov byte ptr [rsi], '-'
inc rsi
neg rdi # if rdi is negative div will produce garbage (the signed division is tricky)
mov r13b, 1

non_negative:

mov rcx, 10
mov rax, rdi

div rcx

cmp eax, 0
je leading_zero


push 0x40

string_loop:
push rdx
xor edx, edx
cmp rax, 0x00
je end_string_loop
div rcx
jmp string_loop


end_string_loop:
pop rdx

cmp rdx, 0x40
je done


mov rdi, rdx
call itoa_digit
mov byte ptr [rsi + r12], al
mov rax, r12
inc rax
cmp r13b, 1
jne skip
inc rax

skip:
inc r12b
jmp end_string_loop


leading_zero:
cmp edx, 0
je zero

mov rdi, rdx
call itoa_digit

mov byte ptr [rsi], al
mov al, 1
cmp r13b, 1
jne skip_1
inc al


skip_1:
jmp done

zero:
mov byte ptr [rsi], '0'
mov al, 1

done:
pop r12
pop r13
ret
