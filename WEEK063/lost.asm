;
; FILE: lost.asm
;
; DESCRIPTION:
; Two threads count, and some steps get lost.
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

ROUNDS                        equ 1000000                       ; how often each thread counts

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Counter:
  dd        0                                                   ; both threads count here
Text:
  db        "counted %d of %d", 10, 0                           ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 1 to the counter a million times.
;
; @details Loading, adding and storing are three steps.
;
; @param   rdi  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Start:
  mov       r10d, ROUNDS                                        ; load the rounds
.Work_Next:
  mov       eax, [Counter]                                      ; load the counter
  inc       eax                                                 ; add 1
  mov       [Counter], eax                                      ; store the counter
  dec       r10d                                                ; one round less
  jnz       .Work_Next                                          ; repeat for all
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
; @brief   Lets two threads count to the same place.
;
; @details The result is different each time.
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
  mov       esi, 0                                              ; load the number for it
  call      Start_Thread                                        ; start the first one
  mov       rbx, rax                                            ; keep its name
  lea       rdi, [Work]                                         ; load address of the function
  mov       esi, 1                                              ; load the number for it
  call      Start_Thread                                        ; start the second one
  mov       r12, rax                                            ; keep its name
  mov       rdi, rbx                                            ; load the first name
  call      Wait_For                                            ; wait for its end
  mov       rdi, r12                                            ; load the second name
  call      Wait_For                                            ; wait for its end
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Counter]                                      ; load the counter
  mov       edx, 2*ROUNDS                                       ; load the right number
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
