; Попов Михаил М3О-335Б-23
; Dll-процедура:
; УМДЕЛ - Вычисление (num1 * num2) / num3
; Версия 1.0.0



    include 'C:\FASM\MZERO.INC'

    format PE DLL native
    entry DllEntryPoint

    section '.data' data readable writeable
        result dd 0

    section '.code' code readable executable

    proc DllEntryPoint hinstDLL, fdwReason, lpvReserved
        mov eax, TRUE
    ret
    endp

    proc УМДЕЛ
        push ebp
        mov ebp, esp
    
        mov eax, [ebp+8]
        mov ecx, [ebp+12]
    
        imul ecx
    
        mov ecx, [ebp+16]
    cmp ecx, 0
    je .ошибка
    
        cdq
        idiv ecx
    
        pop ebp
    ret
    
.ошибка:
        mov eax, 0
        pop ebp
    ret
    endp

    section '.edata' export data readable
        export 'Z7_dll.dll',\
            УМДЕЛ, 'УМДЕЛ'

    section '.reloc' fixups data discardable