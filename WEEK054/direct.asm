;
; FILE: direct.asm
;
; DESCRIPTION:
; Writes a file without the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

OPEN                          equ 2                             ; system call: open a file
WRITE                         equ 1                             ; system call: write bytes
CLOSE                         equ 3                             ; system call: close a file
WRITE_NEW                     equ 0o1101                        ; write, make it, begin empty
RIGHTS                        equ 0o644                         ; we may write, others may read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "direct.txt", 0                                     ; name of the file
Line:
  db        "written by hand", 10                               ; bytes for the file
Line_End:
Text:
  db        "%d bytes written", 10, 0                           ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system to open, write and close.
;
; @details These are the calls behind fopen, fwrite and fclose.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
.main_Open:
  mov       eax, OPEN                                           ; number of the system call
  lea       rdi, [Name_File]                                    ; place 1: address of the name
  mov       esi, WRITE_NEW                                      ; place 2: write, begin empty
  mov       edx, RIGHTS                                         ; place 3: who may use the file
  syscall                                                       ; open it
  mov       rbx, rax                                            ; keep the number of the file
.main_Write:
  mov       eax, WRITE                                          ; number of the system call
  mov       edi, ebx                                            ; place 1: the file
  lea       rsi, [Line]                                         ; place 2: address of the bytes
  mov       edx, Line_End-Line                                  ; place 3: how many
  syscall                                                       ; write them
  mov       r12d, eax                                           ; keep the count
.main_Close:
  mov       eax, CLOSE                                          ; number of the system call
  mov       edi, ebx                                            ; load the file
  syscall                                                       ; close it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, r12d                                           ; load the count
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
