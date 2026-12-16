; numeric_inspector.asm
; Assignment 1: Numeric Data Inspector (NASM, x86-64, Intel syntax)

section .data
    byte_value    db  0x2A ; 1 byte
    word_value    dw  0x1234 ; 2 byte
    dword_value   dd  0x12345678 ; 4 byte
    qword_value   dq  0x1122334455667788; 8 byte

    first_number  dq  125 ; 8 byte
    second_number dq  8 ; 8 byte
    signed_number dq  -37 ; 8 byte

    ; difference between db, dw, dd and dq — is size (1, 2, 4 and 8 byte)
    
    MULTIPLIER    equ 3
    
    ; A variable lives in memory at a real address and holds data, while a constant like MULTIPLIER equ 3 is just a nickname for 3 that the assembler plugs in when building the code—no memory slot needed.

section .bss
    copied_byte     resq 1
    copied_word     resq 1
    copied_dword    resq 1
    copied_qword    resq 1
    copied_first    resq 1
    copied_second   resq 1

    add_result      resq 1
    sub_result      resq 1
    imul_result     resq 1
    div_quotient    resq 1
    div_remainder   resq 1
    signed_add_res  resq 1

section .text
    global main

main:
    mov rbp, rsp
    
    movzx rax, byte [byte_value]
    mov   [copied_byte], rax

    movzx rbx, word [word_value]
    mov   [copied_word], rbx

    mov   eax, dword [dword_value]
    mov   [copied_dword], rax

    mov   rcx, qword [qword_value]
    mov   [copied_qword], rcx

    mov   rax, qword [first_number]
    mov   [copied_first], rax

    mov   rbx, qword [second_number]
    mov   [copied_second], rbx

    mov   rax, qword [first_number]
    add   rax, qword [second_number]
    mov   [add_result], rax

    mov   rax, qword [first_number]
    sub   rax, qword [second_number]
    mov   [sub_result], rax

    mov   rax, qword [first_number]
    mov   rbx, qword [second_number]
    imul  rax, rbx
    mov   [imul_result], rax

    mov   rax, qword [first_number]
    xor   rdx, rdx
    mov   rbx, qword [second_number]
    div   rbx
    mov   [div_quotient], rax
    mov   [div_remainder], rdx

    mov   rax, qword [signed_number]
    add   rax, qword [second_number]
    mov   [signed_add_res], rax

    xor   rax, rax
    ret