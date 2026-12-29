;
; FILE: page.asm
;
; DESCRIPTION:
; Asks the system for memory and gives it back.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern mmap                                                     ; gives pages of memory
extern munmap                                                   ; gives pages back
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAGE                          equ 4096                          ; bytes of one page
READ_WRITE                    equ 3                             ; reading and writing are allowed
PRIVATE                       equ 0x22                          ; belongs to us, and to no file

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "first %d, last %d, rest of the address %d", 10, 0  ; line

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
; @brief   Uses one page.
;
; @details An address of a page always ends with 000 in hex.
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
  mov       dword [rbx], 42                                     ; use the first four bytes
  mov       dword [rbx+PAGE-4], 99                              ; use the last four bytes
  mov       ecx, ebx                                            ; load the lower half of it
  and       ecx, PAGE-1                                         ; keep the lowest 12 bits
  mov       esi, [rbx]                                          ; load the first number
  mov       edx, [rbx+PAGE-4]                                   ; load the last number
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
