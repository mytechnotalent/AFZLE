;
; FILE: write.asm
;
; DESCRIPTION:
; Writes a number into a file and reads it again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern fwrite                                                   ; writes bytes into a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_File:
  db        "score.dat", 0                                      ; name of the file
Mode_Write:
  db        "wb", 0                                             ; write bytes, begin empty
Mode_Read:
  db        "rb", 0                                             ; read bytes
Score:
  dd        4250                                                ; number to keep
Text:
  db        "%d bytes read, score %d", 10, 0                    ; line for the result
Text_No:
  db        "There is no such file.", 10, 0                     ; line for a mistake

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Writes, closes, opens and reads.
;
; @details The number is cleared in between. So it must come from the file.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Write]                                   ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Score]                                        ; place 1: address in memory
  mov       esi, 4                                              ; place 2: bytes of one thing
  mov       edx, 1                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fwrite wrt ..plt                                    ; write the number
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  mov       dword [Score], 0                                    ; forget the number
.main_Read:
  lea       rdi, [Name_File]                                    ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  cmp       rax, 0                                              ; did it work?
  je        .main_No_File                                       ; no, say it
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Score]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, 4                                              ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read four bytes
  mov       r12d, eax                                           ; keep how many it were
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, r12d                                           ; load the count
  mov       edx, [Score]                                        ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  jmp       .main_Pop_Registers                                 ; done
.main_No_File:
  lea       rdi, [Text_No]                                      ; load address of the line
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
