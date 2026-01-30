; Попов Михаил М3О-335Б-23
; Программа, вычисляющая сумму двух чисел
; Версия: 1.0.0


    include 'C:\FASM\INCLUDE\MZERO.INC'

    format PE Console
    entry start

    section '.data' data readable writeable

        msg1 db 'Enter first number: ', 0
        msg1_len = $ - msg1
    
        msg2 db 'Enter second number: ', 0
        msg2_len = $ - msg2
    
        msg_res db 'Sum is: ', 0
        msg_res_len = $ - msg_res

        newline db 13, 10
    
        hStdOut     dd ?
        hStdIn      dd ?
        bytes_io    dd ?
    
        buf_in      rb 16
        buf_out     rb 16

    section '.code' code readable writeable executable

start:
    invoke GetStdHandle, STD_OUTPUT_HANDLE
        mov [hStdOut], eax
    invoke GetStdHandle, STD_INPUT_HANDLE
        mov [hStdIn], eax

    invoke WriteConsole, [hStdOut], msg1, msg1_len, bytes_io, 0
    invoke ReadConsole, [hStdIn], buf_in, 15, bytes_io, 0
    
        mov esi, buf_in
    call StrToInt
        push eax

    invoke WriteConsole, [hStdOut], msg2, msg2_len, bytes_io, 0
    invoke ReadConsole, [hStdIn], buf_in, 15, bytes_io, 0
    
        mov esi, buf_in
    call StrToInt
    
        pop ebx
        add eax, ebx

        mov edi, buf_out
    call IntToStr
    
        push ecx
        push edi
    
    invoke WriteConsole, [hStdOut], msg_res, msg_res_len, bytes_io, 0
    
        pop edi
        pop ecx
    
    invoke WriteConsole, [hStdOut], edi, ecx, bytes_io, 0
    
    invoke WriteConsole, [hStdOut], newline, 2, bytes_io, 0
    invoke ReadConsole, [hStdIn], buf_in, 1, bytes_io, 0
    
    invoke ExitProcess, 0


StrToInt:
        xor eax, eax
        xor ecx, ecx
.next_char:
        mov cl, [esi]
    
    cmp cl, '0'
    jl .done
    cmp cl, '9'
    jg .done
    
        sub cl, '0'
        imul eax, 10
        add eax, ecx
    
        inc esi
    jmp .next_char
.done:
    ret

IntToStr:
        add edi, 10
        mov ebx, 10
        xor ecx, ecx
    
.convert_loop:
        xor edx, edx
        div ebx
    
        add dl, '0'
        dec edi
        mov [edi], dl
        inc ecx
    
    test eax, eax
    jnz .convert_loop
    
    ret

    section '.idata' data import readable
        library kernel, 'kernel32.dll'
  
    import kernel,\
           ExitProcess, 'ExitProcess',\
           GetStdHandle, 'GetStdHandle',\
           ReadConsole, 'ReadConsoleA',\
           WriteConsole, 'WriteConsoleA'