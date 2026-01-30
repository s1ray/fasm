; DLL для анализа битовых множеств
; Автор: Попов Михаил М3О-335Б-23
; Работа с битовыми последовательностями

    include 'C:\FASM\MZERO.inc'

    format PE DLL
    entry DllEntryPoint

    section '.data' data readable writeable

; Буферы для хранения результатов операций
        union_buf db 256 dup(0)
        inter_buf db 256 dup(0)

    section '.code' code readable executable

    proc DllEntryPoint hinstDLL,fdwReason,lpvReserved
        mov eax, TRUE
        ret
    endp

    proc BITSET_ANALYZE
        push ebp
        mov ebp, esp
        push ebx
        push esi
        push edi
    
    ; Получение параметров из стека
        mov esi, [ebp+8]       ; Указатель на последовательность A
        mov edi, [ebp+12]      ; Указатель на последовательность B
        mov ecx, [ebp+16]      ; Длина последовательностей в байтах
    
    ; Вычисление объединения и пересечения для всех байтов
        xor ebx, ebx
    
.process_loop:
    cmp ebx, ecx
    jge .process_done
    
        mov al, [esi+ebx]
        mov ah, [edi+ebx]
    
        push edx
        mov dl, al
        or dl, ah
        mov [union_buf+ebx], dl
    
        mov dl, al
        and dl, ah
        mov [inter_buf+ebx], dl
        pop edx
    
        inc ebx
    jmp .process_loop
    
.process_done:
    ; Проверка: пусто ли множество A?
        xor ebx, ebx
    
.check_a_empty:
    cmp ebx, ecx
    jge .a_is_empty
        mov al, [esi+ebx]
    test al, al
    jnz .a_not_empty
        inc ebx
    jmp .check_a_empty
    
.a_is_empty:
    ; A пусто, проверяем B
        xor ebx, ebx
.check_b_when_a_empty:
    cmp ebx, ecx
    jge .both_empty
        mov al, [edi+ebx]
    test al, al
    jnz .only_a_empty
        inc ebx
    jmp .check_b_when_a_empty
    
.both_empty:
        mov eax, 0
    jmp .return_result
    
.only_a_empty:
        mov eax, 1
    jmp .return_result
    
.a_not_empty:
    ; A не пусто, проверяем B
        xor ebx, ebx
.check_b_empty:
    cmp ebx, ecx
    jge .only_b_empty
        mov al, [edi+ebx]
    test al, al
    jnz .both_not_empty
        inc ebx
    jmp .check_b_empty
    
.only_b_empty:
        mov eax, 2
    jmp .return_result
    
.both_not_empty:
    ; Оба множества не пусты - проверяем равенство
        xor ebx, ebx
.check_equal:
    cmp ebx, ecx
    jge .is_equal
        mov al, [esi+ebx]
    cmp al, [edi+ebx]
    jne .not_equal
        inc ebx
    jmp .check_equal
    
.is_equal:
        mov eax, 3
    jmp .return_result
    
.not_equal:
    ; Проверка: A ⊆ B
        xor ebx, ebx
.check_a_subset:
    cmp ebx, ecx
    jge .a_is_subset
        mov al, [esi+ebx]
    cmp al, [inter_buf+ebx]
    jne .check_b_subset
        inc ebx
    jmp .check_a_subset
    
.a_is_subset:
        mov eax, 4
    jmp .return_result
    
.check_b_subset:
    ; Проверка: B ⊆ A
        xor ebx, ebx
.check_b_subset_loop:
    cmp ebx, ecx
    jge .b_is_subset
        mov al, [edi+ebx]
    cmp al, [inter_buf+ebx]
    jne .check_intersect
        inc ebx
    jmp .check_b_subset_loop
    
.b_is_subset:
        mov eax, 5
    jmp .return_result
    
.check_intersect:
    ; Проверка: пересекаются ли множества?
        xor ebx, ebx
.check_inter_loop:
    cmp ebx, ecx
    jge .is_disjoint
        mov al, [inter_buf+ebx]
    test al, al
    jnz .has_intersection
        inc ebx
    jmp .check_inter_loop
    
.is_disjoint:
        mov eax, 7
    jmp .return_result
    
.has_intersection:
        mov eax, 6
    
.return_result:
    ; Возврат результата через стек в регистры
    ; EAX уже содержит код результата
        mov edx, [ebp+16]      ; length в EDX
        mov ecx, [ebp+12]      ; ptrB в ECX
        mov ebx, [ebp+8]       ; ptrA в EBX
    
        pop edi
        pop esi
        add esp, 4             ; Пропускаем старое значение EBX
        pop ebp
    ret
endp

    section '.edata' export data readable

    export 'Z8_dll.DLL',\
        BITSET_ANALYZE, 'BITSET_ANALYZE'

    section '.reloc' fixups data readable discardable
