;Попов Михаил М3О-335Б-23
;Реализация макросов РInc и РDec
;v 1.0.0



        include 'C:\FASM\INCLUDE\MZERO.INC'

        format PE console
        entry start

        section '.data' data readable writeable
                start_value db 'Start value: ',0
                end_value db 13, 10, 'End value: ',0
                buffer1 db 12 dup(0)
                buffer2 db 12 dup(0)
                value dd 7
    
        section '.code' code readable executable


macro RInc num, count
{
        if num eqtype 0
                repeat count
                        inc [num]
                end repeat
        else
                repeat count
                        inc num
                end repeat
        end if
}

macro RDec num, count
{
        if num eqtype 0
                repeat count
                        dec [num]
                end repeat
        else
                repeat count
                        dec num
                end repeat
        end if
}

macro is number, buffer
{
            push eax ecx edx
            mov eax, number
            mov edi, buffer + 11
            mov       ecx, 10
            mov       byte [edi], 0
            dec       edi
@@:
            xor       edx, edx
            div       ecx
            add       dl, '0'
            mov       [edi], dl
            dec       edi
            or        eax, eax
    jnz     @b
            mov       esi, edi
            inc       esi
            mov       edi, buffer + 11
            sub       edi, esi
            pop edx ecx eax
}

start:
    invoke  GetStdHandle, STD_OUTPUT_HANDLE
            mov       ebx, eax
            
            
    invoke  WriteConsole, ebx, start_value, 13, 0, 0
            mov     eax, [value]
            mov       edi, buffer1 + 11
            is      eax, buffer1
    invoke  WriteConsole, ebx, esi, edi, 0, 0
    
    
    invoke  WriteConsole, ebx, end_value, 13, 0, 0
            mov     eax, value
            RInc    value,7
            RDec    value,2
            mov     eax, [value]
            mov       edi, buffer2 + 11
            is      eax, buffer2
    invoke  WriteConsole, ebx, esi, edi, 0, 0
        
    invoke  ExitProcess, 0

section '.idata' import data readable writeable
    library kernel32,'KERNEL32.DLL'
    
    import kernel32,\
            ExitProcess,'ExitProcess',\
            GetStdHandle,'GetStdHandle',\
            WriteConsole,'WriteConsoleA'