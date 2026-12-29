;
; FILE: palindrome.asm
;
; DESCRIPTION:
; Solution: is a word the same from both sides?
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
Phrase:
  db        "rotator", 0                                        ; word to test
Text:
  db        "%s: %d", 10, 0                                     ; line for the answer

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads a word from both sides at once.
;
; @details First it walks to the end. Then both sides come together.
;
; @param   rdi  address of the word
; @retval  eax  1 for yes, 0 for no
;
Is_Palindrome:
.Is_Palindrome_Start:
  mov       r10, rdi                                            ; begin at the first letter
.Is_Palindrome_End:
  inc       r10                                                 ; go to the next letter
  cmp       byte [r10-1], 0                                     ; was this the end?
  jne       .Is_Palindrome_End                                  ; no, go on
  sub       r10, 2                                              ; go back to the last letter
.Is_Palindrome_Next:
  cmp       rdi, r10                                            ; have both sides met?
  jae       .Is_Palindrome_Yes                                  ; yes, all were equal
  movzx     eax, byte [rdi]                                     ; load the left letter
  cmp       al, [r10]                                           ; compare with the right one
  jne       .Is_Palindrome_No                                   ; they are different
  inc       rdi                                                 ; the left side goes on
  dec       r10                                                 ; the right side comes back
  jmp       .Is_Palindrome_Next                                 ; look again
.Is_Palindrome_Yes:
  mov       eax, 1                                              ; the answer is yes
  ret                                                           ; return to caller
.Is_Palindrome_No:
  xor       eax, eax                                            ; the answer is no
  ret                                                           ; return to caller

;
; @brief   Tests one word.
;
; @details 1 means yes.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Phrase]                                       ; load address of the word
  call      Is_Palindrome                                       ; test it
  mov       edx, eax                                            ; load the answer
  lea       rsi, [Phrase]                                       ; load address of the word
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
