;
; FILE: search.asm
;
; DESCRIPTION:
; Finds a number in a sorted list.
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
Numbers:
  dd        10, 20, 30, 50, 60, 80                              ; must be sorted
Text:
  db        "%d: index %d", 10, 0                               ; line for one search

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Searches a number in a sorted list.
;
; @details It always asks for the middle. Half of the list falls away.
;
; @param   rdi  address of the list
; @param   esi  the number
; @param   edx  how many
; @retval  eax  index of the number, or -1
;
Search:
.Search_Start:
  xor       r10d, r10d                                          ; lowest index that is possible
  lea       r11d, [rdx-1]                                       ; highest index that is possible
.Search_Look:
  mov       eax, -1                                             ; expect that it is not there
  cmp       r10d, r11d                                          ; is anything left?
  jg        .Search_Done                                        ; no, stop
  lea       eax, [r10+r11]                                      ; add both ends
  shr       eax, 1                                              ; the half is the middle
  cmp       [rdi+rax*4], esi                                    ; compare with the middle
  je        .Search_Done                                        ; found
  jl        .Search_Right                                       ; the middle is too small
  lea       r11d, [rax-1]                                       ; go on in the left half
  jmp       .Search_Look                                        ; look again
.Search_Right:
  lea       r10d, [rax+1]                                       ; go on in the right half
  jmp       .Search_Look                                        ; look again
.Search_Done:
  ret                                                           ; return to caller

;
; @brief   Searches 60 and 40.
;
; @details -1 means that the number is not in the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 60                                             ; load the number
  mov       edx, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, 60                                             ; load the number
  mov       edx, eax                                            ; load the index
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Numbers]                                      ; load address of the list
  mov       esi, 40                                             ; load the number
  mov       edx, 6                                              ; load the count
  call      Search                                              ; search it
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, 40                                             ; load the number
  mov       edx, eax                                            ; load the index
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
