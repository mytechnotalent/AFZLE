;
; FILE: think.asm
;
; DESCRIPTION:
; Every thing has a function of its own.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Thing                                                     ; something that lives
.think:
  resq      1                                                   ; address of its function
.x:
  resd      1                                                   ; column
.speed:
  resd      1                                                   ; places that it moves
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Things:
  dq        Walk                                                ; thing 0 walks
  dd        10, 3                                               ; column and speed
  dq        Sleep_On                                            ; thing 1 sleeps
  dd        20, 5                                               ; column and speed
  dq        Walk                                                ; thing 2 walks back
  dd        30, -4                                              ; column and speed
Things_End:
Text:
  db        "x %d", 10, 0                                       ; line for one thing

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a thing by its speed.
;
; @details A speed below zero goes to the left.
;
; @param   rdi  address of the thing
; @retval  None
;
Walk:
.Walk_Move:
  mov       eax, [rdi+Thing.speed]                              ; load the speed
  add       [rdi+Thing.x], eax                                  ; move it
  ret                                                           ; return to caller

;
; @brief   Does nothing at all.
;
; @details A thing that sleeps needs a function, too.
;
; @param   rdi  address of the thing
; @retval  None
;
Sleep_On:
.Sleep_On_Done:
  ret                                                           ; return to caller

;
; @brief   Lets all things think once.
;
; @details It does not know what they do.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Things]                                       ; load address of the first thing
.main_Next:
  mov       rdi, rbx                                            ; load address of the thing
  call      [rbx+Thing.think]                                   ; let it think
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [rbx+Thing.x]                                  ; load its column
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rbx, Thing_size                                     ; go to the next thing
  lea       rax, [Things_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
