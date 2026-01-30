;Попов Михаил М3О-335Б-23
;Реализация макросов РИнк и РДек на русском языке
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

                инкремент equ inc
                декремент equ dec
                если equ if
                иначе equ else
                тип_данных equ eqtype
                конец equ end
                повторение equ repeat


macro РИнк num, count
{
    если num тип_данных 0
            повторение count
            инкремент [num]
            конец повторение
    иначе
            повторение count
            инкремент num
            конец повторение
    конец если
}

macro РДек num, count
{
    если num тип_данных 0
            повторение count
            декремент [num]
            конец повторение
    иначе
            повторение count
            декремент num
            конец повторение
    конец если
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
            РИнк    value,7
            РДек    value,2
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