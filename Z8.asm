; Тестирование DLL для анализа битовых множеств
; Автор: Попов Михаил М3О-335Б-23
; Работа с битовыми последовательностями

    include 'C:\FASM\MZERO.inc'

    format PE console
    entry start

    section '.data' data readable writeable

; Тестовые наборы данных
        setA1 db 10011010b
        setB1 db 01011000b

        setA2 db 10011010b, 00001111b
        setB2 db 01011000b, 11110000b

        setA3 db 10000001b, 00000000b, 11111111b, 10101010b
        setB3 db 01111110b, 11111111b, 00000000b, 01010101b

        setA4 db 00001010b
        setB4 db 10001010b

        setA5 db 00000000b
        setB5 db 11111111b

        setA6 db 11110000b
        setB6 db 11110000b

        setA7 db 00000000b
        setB7 db 00000000b

; Строки для вывода
        msg_header db 'Bit Sequence Analysis', 13, 10
                db '=====================', 13, 10, 0
        msg_test db 'Test ', 0
        msg_setA db 'Set A: ', 0
        msg_setB db 'Set B: ', 0
        msg_rel db 'Relation: ', 0
        msg_nl db 13, 10, 0
        msg_sp db ' ', 0

; Описания отношений между множествами
        rel0 db 'Both A and B are empty', 0
        rel1 db 'A is empty', 0
        rel2 db 'B is empty', 0
        rel3 db 'A equals B', 0
        rel4 db 'A is subset of B (A in B)', 0
        rel5 db 'B is subset of A (B in A)', 0
        rel6 db 'A intersects B', 0
        rel7 db 'A and B are disjoint', 0
        msg_err db 'ERROR', 13, 10, 0

; Рабочие переменные
        buf db 100 dup(0)
        test_num dd 1
        result_code dd 0
        hConsole dd 0
        written dd 0
        dummy_buf db ?

    section '.code' code readable executable

start:
    invoke GetStdHandle, STD_OUTPUT_HANDLE
        mov [hConsole], eax
    
    call print_header
    
    ; Выполнение тестов
        push 1
        push setB1
        push setA1
    call do_test
        add esp, 12
    
        push 2
        push setB2
        push setA2
    call do_test
        add esp, 12
    
        push 4
        push setB3
        push setA3
    call do_test
        add esp, 12
    
        push 1
        push setB4
        push setA4
    call do_test
        add esp, 12
    
        push 1
        push setB5
        push setA5
    call do_test
        add esp, 12
    
        push 1
        push setB6
        push setA6
    call do_test
        add esp, 12
    
        push 1
        push setB7
        push setA7
    call do_test
        add esp, 12
    
    invoke GetStdHandle, STD_INPUT_HANDLE
    invoke ReadConsoleA, eax, dummy_buf, 1, written, 0
    
    invoke ExitProcess, 0

print_msg:
        push ebp
        mov ebp, esp
        push eax
        push ecx
        push esi
    
        mov esi, [ebp+8]
    
        xor ecx, ecx
.cnt:
    cmp byte [esi+ecx], 0
    je .out
        inc ecx
    jmp .cnt
.out:
    invoke WriteConsoleA, [hConsole], esi, ecx, written, 0
    
        pop esi
        pop ecx
        pop eax
        pop ebp
    ret

print_header:
        push msg_header
    call print_msg
        add esp, 4
    ret

print_bitseq:
        push ebp
        mov ebp, esp
        push eax
        push ebx
        push ecx
        push edx
        push esi
        push edi
    
        mov edi, [ebp+8]
        mov ecx, [ebp+12]
        xor ebx, ebx
    
.lp:
    cmp ebx, ecx
    jge .dn
    
        movzx edx, byte [edi+ebx]
    
        push ecx
        mov ecx, 8
        lea esi, [buf]
    
.bitlp:
        shl dl, 1
    jc .one
        mov byte [esi], '0'
    jmp .nx
.one:
        mov byte [esi], '1'
.nx:
        inc esi
        dec ecx
    jnz .bitlp
    
        mov byte [esi], 'b'
        inc esi
        mov byte [esi], 0
    
        push buf
    call print_msg
        add esp, 4
    
        pop ecx
    
        inc ebx
    cmp ebx, ecx
    jge .dn
    
        push msg_sp
    call print_msg
        add esp, 4
    jmp .lp
    
.dn:
        pop edi
        pop esi
        pop edx
        pop ecx
        pop ebx
        pop eax
        pop ebp
    ret

do_test:
        push ebp
        mov ebp, esp
        sub esp, 12
        push esi
        push edi
        push ebx
    
        push msg_test
    call print_msg
    
        mov eax, [test_num]
        add al, '0'
        mov [buf], al
        mov byte [buf+1], ':'
        mov byte [buf+2], 13
        mov byte [buf+3], 10
        mov byte [buf+4], 0
        push buf
    call print_msg
    
        push msg_setA
    call print_msg
    
        push dword [ebp+16]
        push dword [ebp+8]
    call print_bitseq
    
        push msg_nl
    call print_msg
    
        push msg_setB
    call print_msg
    
        push dword [ebp+16]
        push dword [ebp+12]
    call print_bitseq
    
        push msg_nl
    call print_msg
    
    ; Вызов DLL - результат возвращается в EAX
        push dword [ebp+16]
        push dword [ebp+12]
        push dword [ebp+8]
    call [BITSET_ANALYZE]
    ; После вызова: EAX = код результата, EBX = ptrA, ECX = ptrB, EDX = length
    
        mov [result_code], eax
    
    cmp eax, 0
    jl IsError
    cmp eax, 7
    jg IsError
    
        push msg_rel
    call print_msg
    
        mov ebx, [result_code]
    cmp ebx, 0
    je .r0
    cmp ebx, 1
    je .r1
    cmp ebx, 2
    je .r2
    cmp ebx, 3
    je .r3
    cmp ebx, 4
    je .r4
    cmp ebx, 5
    je .r5
    cmp ebx, 6
    je .r6
        push rel7
    call print_msg
    jmp .pr
.r0:
        push rel0
    call print_msg
    jmp .pr
.r1:
        push rel1
    call print_msg
    jmp .pr
.r2:
        push rel2
    call print_msg
    jmp .pr
.r3:
        push rel3
    call print_msg
    jmp .pr
.r4:
        push rel4
    call print_msg
    jmp .pr
.r5:
        push rel5
    call print_msg
    jmp .pr
.r6:
        push rel6
    call print_msg

.pr:
        push msg_nl
    call print_msg
        push msg_nl
    call print_msg
    
        mov eax, [test_num]
        inc eax
        mov [test_num], eax
    
        pop ebx
        pop edi
        pop esi
        mov esp, ebp
        pop ebp
    ret

IsError:
        push msg_err
    call print_msg
    
        mov eax, [test_num]
        inc eax
        mov [test_num], eax
    
        pop ebx
        pop edi
        pop esi
        mov esp, ebp
        pop ebp
    ret

    section '.idata' import data readable

    library Z8,'Z8_dll.DLL',\
            kernel32,'KERNEL32.DLL'

    import Z8,\
        BITSET_ANALYZE, 'BITSET_ANALYZE'

    import kernel32,\
        ExitProcess, 'ExitProcess',\
        GetStdHandle, 'GetStdHandle',\
        WriteConsoleA, 'WriteConsoleA',\
        ReadConsoleA, 'ReadConsoleA'
