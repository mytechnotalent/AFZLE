;
; FILE: broken.asm
;
; DESCRIPTION:
; Exercise: this program has a mistake. Find it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 20, 80, 10                                      ; four numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rdi  address of the list
; @param   esi  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the address
  mov       r12d, esi                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rdi, [Form]                                         ; load address of the line
  mov       esi, [rbx+r13*4]                                    ; load one number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.Show_List_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Should sort four numbers, the smallest first.
;
; @details Three rounds are enough for four numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Numbers]                                      ; load address of the list
  mov       ecx, 3                                              ; three rounds
.main_Round:
  xor       edx, edx                                            ; begin with number 0
.main_Next:
  mov       eax, [rbx+rdx*4]                                    ; load one number
  mov       r8d, [rbx+rdx*4+4]                                  ; load its neighbor
  cmp       eax, r8d                                            ; compare both
  jge       .main_Skip                                          ; branch if the order is right
  mov       [rbx+rdx*4], r8d                                    ; swap them
  mov       [rbx+rdx*4+4], eax                                  ; second half of the swap
.main_Skip:
  inc       edx                                                 ; go to the next pair
  cmp       edx, 3                                              ; compare with the number of pairs
  jl        .main_Next                                          ; repeat for all pairs
  dec       ecx                                                 ; one round less
  jnz       .main_Round                                         ; repeat for all rounds
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 4                                              ; load the count
  call      Show_List                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
