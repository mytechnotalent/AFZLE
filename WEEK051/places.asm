;
; FILE: places.asm
;
; DESCRIPTION:
; Shows where the four kinds of memory lie.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Fixed:
  dd        1                                                   ; a number in .data
Text:
  db        "%-6s %p", 10, 0                                    ; line for one address
Name_Code:
  db        "code", 0                                           ; name of the first kind
Name_Data:
  db        "data", 0                                           ; name of the second kind
Name_Heap:
  db        "heap", 0                                           ; name of the third kind
Name_Stack:
  db        "stack", 0                                          ; name of the last kind

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four addresses.
;
; @details They are different each time, because the system moves them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, 16                                             ; load the size of a small room
  call      malloc wrt ..plt                                    ; ask for it
  mov       rbx, rax                                            ; keep the address
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Code]                                    ; load the name
  lea       rdx, [main]                                         ; load address of this function
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Data]                                    ; load the name
  lea       rdx, [Fixed]                                        ; load address of the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Heap]                                    ; load the name
  mov       rdx, rbx                                            ; load address of the room
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Stack]                                   ; load the name
  mov       rdx, rsp                                            ; load address of the stack
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, rbx                                            ; load address of the room
  call      free wrt ..plt                                      ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
