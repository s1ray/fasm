;Попов Михаил М3О-335Б-23
;Реализация макроса, вычисляющего длину строки
;v.1.0.0


    include 'C:\FASM\INCLUDE\MZERO.INC'

    format PE Console
    entry start

macro RUN_STRLEN_PROGRAM {
        local .strlen_loop, .strlen_done
        local .inttostr_loop, .inttostr_done

    invoke GetStdHandle, STD_OUTPUT_HANDLE
        mov [hStdOut], eax

        mov esi, my_string 
        xor ecx, ecx       
.strlen_loop:
    cmp byte [esi], 0
    je .strlen_done
        inc esi
        inc ecx
    jmp .strlen_loop
.strlen_done:

        mov eax, ecx       
        mov edi, buf_out   
    
        add edi, 10        
        mov ebx, 10
        xor ecx, ecx       
    
.inttostr_loop:
        xor edx, edx
        div ebx
        add dl, '0'
        dec edi
        mov [edi], dl
        inc ecx
    test eax, eax
    jnz .inttostr_loop

    invoke WriteConsole, [hStdOut], msg_len, msg_len_len, bytes_io, 0
    invoke WriteConsole, [hStdOut], edi, ecx, bytes_io, 0 

    invoke ExitProcess, 0
}

section '.data' data readable writeable

        my_string db 'This is the line', 0  
    
        msg_len db 'String length is: ', 0
        msg_len_len = $ - msg_len
    
        hStdOut dd ?
        bytes_io dd ?
    
        buf_out rb 16 

    section '.code' code readable writeable executable
start:
    RUN_STRLEN_PROGRAM 

    section '.idata' data import readable
        library kernel, 'kernel32.dll'
  
    import kernel,\
           ExitProcess, 'ExitProcess',\
           GetStdHandle, 'GetStdHandle',\
           WriteConsole, 'WriteConsoleA'