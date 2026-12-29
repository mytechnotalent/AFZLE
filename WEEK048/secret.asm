;
; FILE: secret.asm
;
; DESCRIPTION:
; Solution: a secret message for a friend.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Message:
  db        "MEET ME IN THE LOBBY", 0                           ; text to hide

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves every letter from A to Z some places on.
;
; @details Behind Z it begins again with A. Everything else stays.
;
; @param   rdi  address of the text
; @param   esi  how many places, 0 to 25
; @retval  None
;
Move_Letters:
.Move_Letters_Next:
  movzx     eax, byte [rdi]                                     ; load one letter
  cmp       eax, 0                                              ; is this the end?
  je        .Move_Letters_Done                                  ; yes, stop
  sub       eax, 'A'                                            ; A becomes 0
  cmp       eax, 25                                             ; is it a letter from A to Z?
  ja        .Move_Letters_Skip                                  ; no, leave it alone
  add       eax, esi                                            ; move it on
  cmp       eax, 26                                             ; is it behind Z?
  jb        .Move_Letters_Store                                 ; no, it is good
  sub       eax, 26                                             ; begin again with A
.Move_Letters_Store:
  add       eax, 'A'                                            ; make it a letter again
  mov       [rdi], al                                           ; store it
.Move_Letters_Skip:
  inc       rdi                                                 ; go to the next letter
  jmp       .Move_Letters_Next                                  ; repeat
.Move_Letters_Done:
  ret                                                           ; return to caller

;
; @brief   Hides a message and shows it again.
;
; @details 26 - 3 is 23, and that turns everything back.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Message]                                      ; load address of the text
  mov       esi, 3                                              ; load the step
  call      Move_Letters                                        ; hide it
  lea       rdi, [Message]                                      ; load address of the text
  call      puts wrt ..plt                                      ; show the secret text
  lea       rdi, [Message]                                      ; load address of the text
  mov       esi, 23                                             ; load the step back
  call      Move_Letters                                        ; make it readable
  lea       rdi, [Message]                                      ; load address of the text
  call      puts wrt ..plt                                      ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
