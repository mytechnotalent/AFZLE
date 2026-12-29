;
; FILE: write.asm
;
; DESCRIPTION:
; Writes to a part of a register and shows the whole.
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
Text_Bl:
  db        "after bl   %016llX", 10, 0                         ; line for the first test
Text_Bx:
  db        "after bx   %016llX", 10, 0                         ; line for the second test
Text_Ebx:
  db        "after ebx  %016llX", 10, 0                         ; line for the third test

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes to bl, bx and ebx.
;
; @details Small parts leave the rest alone. A write to ebx clears the upper half.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
.main_Byte:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits
  mov       bl, 0xFF                                            ; write the lowest byte
  lea       rdi, [Text_Bl]                                      ; load address of the line
  mov       rsi, rbx                                            ; load the whole register
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Word:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       bx, 0xFFFF                                          ; write the lowest two bytes
  lea       rdi, [Text_Bx]                                      ; load address of the line
  mov       rsi, rbx                                            ; load the whole register
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Dword:
  mov       rbx, 0x1122334455667788                             ; fill all 64 bits again
  mov       ebx, 0xFFFFFFFF                                     ; write the lower half
  lea       rdi, [Text_Ebx]                                     ; load address of the line
  mov       rsi, rbx                                            ; load the whole register
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
