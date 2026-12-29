;
; FILE: door.asm
;
; DESCRIPTION:
; A lock made of one instruction.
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
Coins:
  dd        1000000                                             ; coins in the left bag
  dd        0                                                   ; coins in the right bag
Door:
  dd        0                                                   ; 1 while somebody is inside
Text:
  db        "left %d, right %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Waits until the door is open and closes it behind itself.
;
; @details xchg swaps in one single step, so only one thread can win.
;
; @param   None
; @retval  None
;
Enter_Door:
.Enter_Door_Try:
  mov       eax, 1                                              ; 1 means closed
  xchg      eax, [Door]                                         ; close it, and see how it was
  cmp       eax, 0                                              ; was it open?
  je        .Enter_Door_Done                                    ; yes, we are inside
  pause                                                         ; give the other one some time
  jmp       .Enter_Door_Try                                     ; try again
.Enter_Door_Done:
  ret                                                           ; return to caller

;
; @brief   Opens the door for the next one.
;
; @details Only the one who is inside may call it.
;
; @param   None
; @retval  None
;
Leave_Door:
.Leave_Door_Open:
  mov       dword [Door], 0                                     ; 0 means open
  ret                                                           ; return to caller

;
; @brief   Moves coins until the left bag is empty.
;
; @details Between the door and the end nobody else touches the bags.
;
; @param   rdi  a number that it does not need
; @retval  eax  0
;
Work:
.Work_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.Work_Next:
  call      Enter_Door                                          ; wait until nobody is inside
  mov       r10d, [Coins]                                       ; load the left bag
  cmp       r10d, 0                                             ; is it empty?
  je        .Work_Empty                                         ; yes, stop
  dec       dword [Coins]                                       ; take one coin
  inc       dword [Coins+4]                                     ; put it into the right bag
  call      Leave_Door                                          ; let the others in
  jmp       .Work_Next                                          ; next coin
.Work_Empty:
  call      Leave_Door                                          ; let the others in
  xor       eax, eax                                            ; load 0, all is well
.Work_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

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
; @brief   Two threads move coins from the left bag to the right one.
;
; @details The sum must always be one million.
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
  mov       esi, [Coins]                                        ; load the left bag
  mov       edx, [Coins+4]                                      ; load the right bag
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
