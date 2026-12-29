;
; FILE: inside.asm
;
; DESCRIPTION:
; A program that shows the bytes of its own instructions.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text_Byte:
  db        "%02X ", 0                                          ; one byte
Text_End:
  db        10, 0                                               ; new line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Four instructions that never run.
;
; @details They are only here to be looked at.
;
; @param   None
; @retval  None
;
Sample:
.Sample_Start:
  mov       eax, 5                                              ; put 5 into eax
  mov       ecx, 5                                              ; put 5 into ecx
  add       eax, ecx                                            ; add ecx to eax
  ret                                                           ; return to caller
.Sample_End:

;
; @brief   Shows every byte of Sample.
;
; @details Code is only memory. So a program can read it like any other bytes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rbx, [Sample]                                       ; load address of the first byte
  lea       r12, [Sample.Sample_End]                            ; load address behind the last byte
.main_Next:
  lea       rdi, [Text_Byte]                                    ; load address of the text
  movzx     esi, byte [rbx]                                     ; load one byte of code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       rbx                                                 ; go to the next byte
  cmp       rbx, r12                                            ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
  lea       rdi, [Text_End]                                     ; load address of the new line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
