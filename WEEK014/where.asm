;
; FILE: where.asm
;
; DESCRIPTION:
; Shows at which addresses the parts of a program lie in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern malloc                                                   ; gets memory from the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

HEAP_BYTES                    equ 64                            ; bytes that we want from the heap

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Code:
  db        "code   %p", 10, 0                                  ; line for the code
Text_Data:
  db        "data   %p", 10, 0                                  ; line for the data
Text_Room:
  db        "room   %p", 10, 0                                  ; line for the empty room
Text_Heap:
  db        "heap   %p", 10, 0                                  ; line for the heap
Text_Stack:
  db        "stack  %p", 10, 0                                  ; line for the stack

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Room:
  resb      16                                                  ; 16 bytes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows five addresses.
;
; @details One line for the code, the data, the empty room, the heap and the stack.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Code:
  lea       rdi, [Text_Code]                                    ; load address of the line
  lea       rsi, [main]                                         ; load address of the code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Data:
  lea       rdi, [Text_Data]                                    ; load address of the line
  lea       rsi, [Text_Code]                                    ; load address of the data
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Room:
  lea       rdi, [Text_Room]                                    ; load address of the line
  lea       rsi, [Room]                                         ; load address of the empty room
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Heap:
  mov       edi, HEAP_BYTES                                     ; load the number of bytes
  call      malloc wrt ..plt                                    ; get them
  lea       rdi, [Text_Heap]                                    ; load address of the line
  mov       rsi, rax                                            ; load address of the new bytes
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Stack:
  lea       rdi, [Text_Stack]                                   ; load address of the line
  mov       rsi, rsp                                            ; load address of the stack top
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
