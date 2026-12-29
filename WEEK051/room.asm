;
; FILE: room.asm
;
; DESCRIPTION:
; Asks the heap for a room and gives it back.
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
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Uses a room for three numbers.
;
; @details The address is only known while the program runs.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, 12                                             ; load the size in bytes
  call      malloc wrt ..plt                                    ; ask for a room
  cmp       rax, 0                                              ; was there no room?
  je        .main_Pop_Registers                                 ; then stop
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 30                                     ; store the first number
  mov       dword [rbx+4], 12                                   ; store the second number
  mov       dword [rbx+8], 42                                   ; store the sum
  mov       esi, [rbx]                                          ; load the first number
  mov       edx, [rbx+4]                                        ; load the second number
  mov       ecx, [rbx+8]                                        ; load the sum
  lea       rdi, [Text]                                         ; load address of the line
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
