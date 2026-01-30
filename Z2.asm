;Попов Михаил М3О-335Б-23
;Программа, вычисляющая длину строки
;v.1.0.0


    include 'C:\FASM\INCLUDE\MZERO.INC'

    format PE Console
    entry start

    section '.data' data readable writeable

        my_string db 'This is the line', 0  
    
        msg_len db 'String length is: ', 0
        msg_len_len = $ - msg_len
    
        hStdOut dd ?
        bytes_io dd ?
    
        buf_out rb 16 

    section '.code' code readable writeable executable
start:
    invoke GetStdHandle, STD_OUTPUT_HANDLE
        mov [hStdOut], eax

        mov esi, my_string
    call StrLen

        mov eax, ecx
        mov edi, buf_out
    call IntToStr
    
    invoke WriteConsole, [hStdOut], msg_len, msg_len_len, bytes_io, 0

    invoke WriteConsole, [hStdOut], edi, ecx, bytes_io, 0 

    invoke ExitProcess, 0

StrLen:
        xor ecx, ecx
.loop:
    cmp byte [esi], 0
    je .done
        inc esi
        inc ecx
    jmp .loop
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
           WriteConsole, 'WriteConsoleA'