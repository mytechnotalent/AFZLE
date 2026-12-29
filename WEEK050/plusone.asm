;
; FILE: plusone.asm
;
; DESCRIPTION:
; Writes a function that adds 1, byte by byte, and calls it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 27, 2026
; UPDATE DATE: December 27, 2026
;

default rel                                                     ; addresses are relative to rip

extern mmap                                                     ; gives pages of memory
extern mprotect                                                 ; changes what is allowed
extern munmap                                                   ; gives pages back
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
READ_WRITE                    equ 3                             ; reading and writing are allowed
READ_EXECUTE                  equ 5                             ; reading and running are allowed
PRIVATE                       equ 0x22                          ; belongs to us, and to no file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Machine_Code:
  db        0x8D, 0x47, 0x01                                    ; lea eax, [rdi+1]
  db        0xC3                                                ; ret
Text:
  db        "41 and 1 is %d", 10, 0                             ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks the system for memory.
;
; @details The memory is empty: every byte is 0.
;
; @param   edi  how many bytes
; @retval  rax  address of the first page
;
Get_Pages:
.Get_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, edi                                            ; place 2: how many bytes
  xor       edi, edi                                            ; place 1: any address is good
  mov       edx, READ_WRITE                                     ; place 3: what is allowed
  mov       ecx, PRIVATE                                        ; place 4: what kind of memory
  mov       r8d, -1                                             ; place 5: no file
  xor       r9d, r9d                                            ; place 6: begin at 0
  call      mmap wrt ..plt                                      ; ask Linux
.Get_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Changes what is allowed with one page.
;
; @details From now on the processor checks every access.
;
; @param   rdi  address of the page
; @param   esi  what is allowed
; @retval  None
;
Set_Rights:
.Set_Rights_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edx, esi                                            ; place 3: what is allowed
  mov       esi, PAGE                                           ; place 2: how many bytes
  call      mprotect wrt ..plt                                  ; tell Linux
.Set_Rights_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Gives pages back to the system.
;
; @details After that the addresses belong to nobody.
;
; @param   rdi  address of the first page
; @param   esi  how many bytes
; @retval  None
;
Free_Pages:
.Free_Pages_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  call      munmap wrt ..plt                                    ; tell Linux
.Free_Pages_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Copies four bytes into a page and calls them with 41.
;
; @details First the page can be written, then it can be run. Never both.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, PAGE                                           ; load the size of one page
  call      Get_Pages                                           ; ask for it
  mov       rbx, rax                                            ; keep the address
  mov       eax, [Machine_Code]                                 ; load all four bytes
  mov       [rbx], eax                                          ; copy them
  mov       rdi, rbx                                            ; load the address
  mov       esi, READ_EXECUTE                                   ; it may run now
  call      Set_Rights                                          ; change the page
  mov       edi, 41                                             ; load the parameter
  call      rbx                                                 ; run the bytes
  mov       esi, eax                                            ; load the answer
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, rbx                                            ; load the address
  mov       esi, PAGE                                           ; load the size
  call      Free_Pages                                          ; give it back
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
