; Попов Михаил М3О-335Б-23
; Версия 1.0.0

    include 'C:\FASM\MZERO.INC'

    format PE Console
    entry start

    section '.data' data readable writeable
        буфер_преобразования    db 16 dup(0)
        хэндл_консоли           dd 0

        сообщение_тест1         db 'Test 1 (10 * 5 / 2) = ', 0
        сообщение_тест2         db 'Test 2 (20 * 6 / 4) = ', 0
        сообщение_тест3         db 'Test 3 (100 * 2 / 5) = ', 0
        перевод_строки          db 0Dh, 0Ah, 0

    section '.code' code readable executable

start:
    invoke GetStdHandle, STD_OUTPUT_HANDLE
        mov [хэндл_консоли], eax

        push 2
        push 5
        push 10
    call [УМДЕЛ]
        add esp, 12
    
        push eax
        push сообщение_тест1
    call печать_строки
        add esp, 4
        pop eax
    
    call печать_числа
    
        push перевод_строки
    call печать_строки
        add esp, 4

        push 4
        push 6
        push 20
    call [УМДЕЛ]
        add esp, 12
    
        push eax
        push сообщение_тест2
    call печать_строки
        add esp, 4
    pop eax
    
    call печать_числа
    
        push перевод_строки
    call печать_строки
        add esp, 4

        push 5
        push 2
        push 100
    call [УМДЕЛ]
        add esp, 12
    
        push eax
        push сообщение_тест3
    call печать_строки
        add esp, 4
        pop eax
    
    call печать_числа
    
        push перевод_строки
    call печать_строки
        add esp, 4

    invoke ExitProcess, 0

печать_строки:
        push ebp
    mov ebp, esp
        push esi
        push edi
        push ecx
    
        mov esi, [ebp+8]
        xor ecx, ecx
        mov edi, esi
    
.цикл_подсчета:
    cmp byte [edi], 0
    je .печать
        inc ecx
        inc edi
    jmp .цикл_подсчета
    
.печать:
    invoke WriteConsoleA, [хэндл_консоли], esi, ecx, 0, 0
    
        pop ecx
        pop edi
        pop esi
        pop ebp
    ret

печать_числа:
        pushad
        mov ebx, eax
        mov edi, буфер_преобразования + 15
        mov byte [edi], 0
        dec edi
    
    cmp ebx, 0
    jge .положительное
        neg ebx
        mov byte [буфер_преобразования], '-'
    
.положительное:
        mov eax, ebx
    cmp eax, 0
    je .ноль
    
        mov ecx, 10
    
.цикл_преобразования:
        xor edx, edx
        div ecx
        add dl, '0'
        mov [edi], dl
        dec edi
    test eax, eax
    jnz .цикл_преобразования
    
        inc edi
        push edi
    call печать_строки
        add esp, 4
    jmp .завершение
    
.ноль:
        mov byte [edi], '0'
        inc edi
        push edi
    call печать_строки
        add esp, 4
    
.завершение:
        popad
    ret

    section '.idata' import data readable
    library Z7,'Z7_dll.dll', \
            kernel32,'KERNEL32.DLL'

    import Z7, \
        УМДЕЛ, 'УМДЕЛ'

    import kernel32, \
        ExitProcess, 'ExitProcess', \
        GetStdHandle, 'GetStdHandle', \
        WriteConsoleA, 'WriteConsoleA'