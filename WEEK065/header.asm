;
; FILE: header.asm
;
; DESCRIPTION:
; A program that looks at its own file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Path:
  db        "/proc/self/exe", 0                                 ; Linux: always this program
Text:
  db        "%02X %c%c%c, %d bits, machine %04X", 10, 0         ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Path]                                         ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Bytes]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, MOST                                           ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read the beginning
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.Load_Myself_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  movzx     esi, byte [rbx]                                     ; load the first byte
  movzx     edx, byte [rbx+1]                                   ; load the letter E
  movzx     ecx, byte [rbx+2]                                   ; load the letter L
  movzx     r8d, byte [rbx+3]                                   ; load the letter F
  movzx     r9d, byte [rbx+4]                                   ; 1 for 32 bits, 2 for 64 bits
  shl       r9d, 5                                              ; make 32 or 64 out of it
  movzx     eax, word [rbx+18]                                  ; load the kind of processor
  sub       rsp, 8                                              ; keep the stack aligned
  push      rax                                                 ; place 7 goes to the stack
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rsp, 16                                             ; release place 7
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
