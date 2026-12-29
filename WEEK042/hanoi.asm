;
; FILE: hanoi.asm
;
; DESCRIPTION:
; Moves a tower from one place to another.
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
Text:
  db        "disk %d from %c to %c", 10, 0                      ; line for one move

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a tower of n disks.
;
; @details First the smaller tower goes away, then the largest disk, then it returns.
;
; @param   edi  n
; @param   esi  from
; @param   edx  to
; @param   ecx  the third place
; @retval  None
;
Move_Tower:
.Move_Tower_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, edi                                            ; keep n
  mov       r12d, esi                                           ; keep the start
  mov       r13d, edx                                           ; keep the goal
  mov       r14d, ecx                                           ; keep the third place
  cmp       ebx, 0                                              ; is there no disk?
  je        .Move_Tower_Pop_Registers                           ; then there is nothing to do
.Move_Tower_Away:
  lea       edi, [rbx-1]                                        ; all without the largest disk
  mov       esi, r12d                                           ; from the start
  mov       edx, r14d                                           ; to the third place
  mov       ecx, r13d                                           ; the goal is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Disk:
  mov       esi, ebx                                            ; load the number of the disk
  mov       edx, r12d                                           ; load the start
  mov       ecx, r13d                                           ; load the goal
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the move
.Move_Tower_Back:
  lea       edi, [rbx-1]                                        ; the smaller tower again
  mov       esi, r14d                                           ; from the third place
  mov       edx, r13d                                           ; to the goal
  mov       ecx, r12d                                           ; the start is free to use
  call      Move_Tower                                          ; solve the smaller task
.Move_Tower_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves three disks from A to C.
;
; @details It needs seven moves.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 3                                              ; three disks
  mov       esi, 'A'                                            ; from A
  mov       edx, 'C'                                            ; to C
  mov       ecx, 'B'                                            ; B is the third place
  call      Move_Tower                                          ; begin
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
