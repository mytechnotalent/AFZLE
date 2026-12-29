;
; FILE: copy_text.asm
;
; DESCRIPTION:
; Solution: makes a copy of a text.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Phrase:
  db        "Keep me safe", 0                                   ; text to copy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Copies a text into a new room.
;
; @details The caller must give the room back.
;
; @param   rdi  address of the text
; @retval  rax  address of the copy
;
Copy_Text:
.Copy_Text_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, rdi                                            ; keep address of the text
  xor       r12d, r12d                                          ; nothing is counted yet
.Copy_Text_Length:
  inc       r12d                                                ; count one letter, also the 0
  cmp       byte [rbx+r12-1], 0                                 ; was this the end?
  jne       .Copy_Text_Length                                   ; no, go on
  mov       edi, r12d                                           ; load the size
  call      malloc wrt ..plt                                    ; ask for a room
  xor       r10d, r10d                                          ; begin with letter 0
.Copy_Text_Next:
  mov       r11b, [rbx+r10]                                     ; load one letter
  mov       [rax+r10], r11b                                     ; store it in the copy
  inc       r10d                                                ; go to the next letter
  cmp       r10d, r12d                                          ; compare with the size
  jl        .Copy_Text_Next                                     ; repeat for all
.Copy_Text_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Copies a text and changes the copy.
;
; @details The first text stays as it was.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Phrase]                                       ; load address of the text
  call      Copy_Text                                           ; make a copy
  mov       rbx, rax                                            ; keep its address
  mov       byte [rbx], 'D'                                     ; change the copy
  mov       rdi, rbx                                            ; load address of the copy
  call      puts wrt ..plt                                      ; show it
  lea       rdi, [Phrase]                                       ; load address of the text
  call      puts wrt ..plt                                      ; show it
  mov       rdi, rbx                                            ; load address of the copy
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
