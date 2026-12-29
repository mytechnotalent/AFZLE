;
; FILE: loading.asm
;
; DESCRIPTION:
; Solution: the game goes on while a level is loaded.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern pthread_create                                           ; starts a thread
extern pthread_join                                             ; waits for a thread

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Ready:
  dd        0                                                   ; 1 when the level is there
Level:
  dd        0                                                   ; the level, here only a number
Text:
  db        "level %d is there, did we draw? %d", 10, 0         ; last line

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads a level, which takes a while.
;
; @details The order of the two last stores is important.
;
; @param   rdi  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r10d, 50000000                                      ; a long way
.Work_Next:
  dec       r10d                                                ; one step
  jnz       .Work_Next                                          ; repeat for all
  mov       dword [Level], 7                                    ; first the level
  mov       dword [Ready], 1                                    ; then the flag
  xor       eax, eax                                            ; load 0, all is well
  ret                                                           ; the thread ends here

;
; @brief   Starts a function as a thread of its own.
;
; @details It returns at once. Both run at the same time now.
;
; @param   rdi  address of the function
; @param   rsi  a number for it
; @retval  rax  name of the thread
;
Start_Thread:
.Start_Thread_Push_Registers:
  sub       rsp, 24                                             ; room for the name of the thread
  mov       rdx, rdi                                            ; place 3: the function
  mov       rcx, rsi                                            ; place 4: the number for it
  mov       rdi, rsp                                            ; place 1: room for the name
  xor       esi, esi                                            ; place 2: nothing special
  call      pthread_create wrt ..plt                            ; ask Linux
  mov       rax, [rsp]                                          ; load the name
.Start_Thread_Pop_Registers:
  add       rsp, 24                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Waits until a thread is at its end.
;
; @details While it waits, it needs no time of the processor.
;
; @param   rdi  name of the thread
; @retval  None
;
Wait_For:
.Wait_For_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  xor       esi, esi                                            ; we don't need its answer
  call      pthread_join wrt ..plt                              ; wait
.Wait_For_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws pictures until the level is there.
;
; @details The thread writes the flag last. So the level is complete then.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 0                                              ; it needs no number
  call      Start_Thread                                        ; start it
  mov       rbx, rax                                            ; keep its name
  xor       r12d, r12d                                          ; no picture is drawn yet
.main_Draw:
  mov       r12d, 1                                             ; draw the waiting room
  pause                                                         ; a short break
  cmp       dword [Ready], 0                                    ; is the level there?
  je        .main_Draw                                          ; no, draw the next picture
  mov       rdi, rbx                                            ; load its name
  call      Wait_For                                            ; wait for its end
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Level]                                        ; load the level
  mov       edx, r12d                                           ; load the answer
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
