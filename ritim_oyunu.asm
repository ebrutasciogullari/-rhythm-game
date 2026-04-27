.MODEL SMALL
.STACK 100h
.DATA
y1 DB 0
x1 DB 15
c1 DB 'A'
y2 DB 6
x2 DB 30
c2 DB 'S'
y3 DB 12
x3 DB 45
c3 DB 'D'
y4 DB 18
x4 DB 60
c4 DB 'F'
keys DB 'A', 'S', 'D', 'F'
lanes DB 15, 30, 45, 60
score DW 0
combo DW 0
lives DB 3
delay DW 8
seed DW 1234h
m_scr DB 'SKOR: $'
m_cmb DB 'COMBO: $'
m_can DB 'CAN: $'
m_end DB '--- GAME OVER ---$'
m_res DB 'RESTART: ENTER$'
.CODE
START:
    MOV AX, @DATA
    MOV DS, AX
INIT_GAME:
    MOV [score], 0
    MOV [combo], 0
    MOV [lives], 3
    MOV [delay], 8
    MOV [y1], 0
    MOV [x1], 15
    MOV [c1], 'A'
    MOV [y2], 6
    MOV [x2], 30
    MOV [c2], 'S'
    MOV [y3], 12
    MOV [x3], 45
    MOV [c3], 'D'
    MOV [y4], 18
    MOV [x4], 60
    MOV [c4], 'F'
    MOV AX, 03h
    INT 10h
    CALL FULL_DRAW_UI
MAIN_LOOP:
    ; === 1. Harf ===
    CALL SIL_H1
    INC [y1]
    CMP [y1], 20
    JLE D1
    CALL RESET_H1
    DEC [lives] 
    MOV [combo], 0
    CALL UPDATE_UI
    CMP [lives], 0
    JE GAME_OVER
D1:
    CALL CIZ_H1
    ; === 2. Harf ===
    CALL SIL_H2
    INC [y2]
    CMP [y2], 20
    JLE D2
    CALL RESET_H2
    DEC [lives] 
    MOV [combo], 0
    CALL UPDATE_UI
    CMP [lives], 0
    JE GAME_OVER
D2:
    CALL CIZ_H2
    ; === 3. Harf ===
    CALL SIL_H3
    INC [y3]
    CMP [y3], 20
    JLE D3
    CALL RESET_H3
    DEC [lives] 
    MOV [combo], 0
    CALL UPDATE_UI
    CMP [lives], 0
    JE GAME_OVER
D3:
    CALL CIZ_H3
    ; === 4. Harf ===
    CALL SIL_H4
    INC [y4]
    CMP [y4], 20
    JLE D4
    CALL RESET_H4
    DEC [lives] 
    MOV [combo], 0
    CALL UPDATE_UI
    CMP [lives], 0
    JE GAME_OVER
D4:
    CALL CIZ_H4
    ; === Klavye Bekleme Döngüsü ===
    MOV CX, [delay]
KBD_LOOP:
    PUSH CX
    MOV AH, 01h
    INT 16h
    POP CX
    LOOP KBD_LOOP
    MOV AH, 01h
    INT 16h
    JNZ KEY_PRESSED
    JMP MAIN_LOOP
KEY_PRESSED:
    MOV AH, 00h
    INT 16h
    AND AL, 0DFh
   
    CMP AL, [c1]
    JNE TRY_H2
    CMP [y1], 18
    JL TRY_H2 ; 
    INC [score]
    INC [combo]
    CALL UPDATE_DELAY
    CALL RESET_H1
    CALL UPDATE_UI
    JMP MAIN_LOOP
TRY_H2:
    CMP AL, [c2]
    JNE TRY_H3
    CMP [y2], 18
    JL TRY_H3
    INC [score]
    INC [combo]
    CALL UPDATE_DELAY
    CALL RESET_H2
    CALL UPDATE_UI
    JMP MAIN_LOOP
TRY_H3:
    CMP AL, [c3]
    JNE TRY_H4
    CMP [y3], 18
    JL TRY_H4
    INC [score]
    INC [combo]
    CALL UPDATE_DELAY
    CALL RESET_H3
    CALL UPDATE_UI
    JMP MAIN_LOOP
TRY_H4:
    CMP AL, [c4]
    JNE FAIL_KEY
    CMP [y4], 18
    JL FAIL_KEY 
    INC [score]
    INC [combo]
    CALL UPDATE_DELAY
    CALL RESET_H4
    CALL UPDATE_UI
    JMP MAIN_LOOP
FAIL_KEY:

    DEC [lives]
    MOV [combo], 0
    CALL UPDATE_UI
    CMP [lives], 0
    JE GAME_OVER
   
    
FLUSH_BUFFER:
    MOV AH, 01h
    INT 16h
    JZ FLUSH_DONE 
    MOV AH, 00h
    INT 16h 
    JMP FLUSH_BUFFER
FLUSH_DONE:
    JMP MAIN_LOOP 
GAME_OVER:
    MOV AX, 03h
    INT 10h
    MOV DH, 10
    MOV DL, 30
    CALL SET_CURSOR
    LEA DX, m_end
    MOV AH, 09h
    INT 21h
    MOV DH, 12
    MOV DL, 30
    CALL SET_CURSOR
    LEA DX, m_scr
    MOV AH, 09h
    INT 21h
    MOV AX, [score]
    CALL PRINT_NUM
    MOV DH, 14
    MOV DL, 30
    CALL SET_CURSOR
    LEA DX, m_res
    MOV AH, 09h
    INT 21h
WAIT_RETRY:
    MOV AH, 00h
    INT 16h
    CMP AL, 13
    JNE WAIT_RETRY
    JMP INIT_GAME
; ==================== PROSEDÜRLER ====================
SIL_H1 PROC
    MOV DH, [y1]
    MOV DL, [x1]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    CMP DH, 20
    JNE SIL1_DONE
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, '='
    MOV AH, 0Eh
    INT 10h
SIL1_DONE:
    RET
SIL_H1 ENDP
CIZ_H1 PROC
    MOV DH, [y1]
    MOV DL, [x1]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, [c1]
    MOV AH, 0Eh
    INT 10h
    RET
CIZ_H1 ENDP
SIL_H2 PROC
    MOV DH, [y2]
    MOV DL, [x2]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    CMP DH, 20
    JNE SIL2_DONE
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, '='
    MOV AH, 0Eh
    INT 10h
SIL2_DONE:
    RET
SIL_H2 ENDP
CIZ_H2 PROC
    MOV DH, [y2]
    MOV DL, [x2]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, [c2]
    MOV AH, 0Eh
    INT 10h
    RET
CIZ_H2 ENDP
SIL_H3 PROC
    MOV DH, [y3]
    MOV DL, [x3]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    CMP DH, 20
    JNE SIL3_DONE
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, '='
    MOV AH, 0Eh
    INT 10h
SIL3_DONE:
    RET
SIL_H3 ENDP
CIZ_H3 PROC
    MOV DH, [y3]
    MOV DL, [x3]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, [c3]
    MOV AH, 0Eh
    INT 10h
    RET
CIZ_H3 ENDP
SIL_H4 PROC
    MOV DH, [y4]
    MOV DL, [x4]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    CMP DH, 20
    JNE SIL4_DONE
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, '='
    MOV AH, 0Eh
    INT 10h
SIL4_DONE:
    RET
SIL_H4 ENDP
CIZ_H4 PROC
    MOV DH, [y4]
    MOV DL, [x4]
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, [c4]
    MOV AH, 0Eh
    INT 10h
    RET
CIZ_H4 ENDP
RESET_H1 PROC
    CALL SIL_H1
    MOV [y1], 0
    ADD [seed], 0123h
    MOV AX, [seed]
    AND AX, 03h
    MOV BX, AX
    MOV AL, [lanes + BX]
    MOV [x1], AL
    MOV AL, [keys + BX]
    MOV [c1], AL
    RET
RESET_H1 ENDP
RESET_H2 PROC
    CALL SIL_H2
    MOV [y2], 0
    ADD [seed], 0456h
    MOV AX, [seed]
    AND AX, 03h
    MOV BX, AX
    MOV AL, [lanes + BX]
    MOV [x2], AL
    MOV AL, [keys + BX]
    MOV [c2], AL
    RET
RESET_H2 ENDP
RESET_H3 PROC
    CALL SIL_H3
    MOV [y3], 0
    ADD [seed], 0789h
    MOV AX, [seed]
    AND AX, 03h
    MOV BX, AX
    MOV AL, [lanes + BX]
    MOV [x3], AL
    MOV AL, [keys + BX]
    MOV [c3], AL
    RET
RESET_H3 ENDP
RESET_H4 PROC
    CALL SIL_H4
    MOV [y4], 0
    ADD [seed], 09ABh
    MOV AX, [seed]
    AND AX, 03h
    MOV BX, AX
    MOV AL, [lanes + BX]
    MOV [x4], AL
    MOV AL, [keys + BX]
    MOV [c4], AL
    RET
RESET_H4 ENDP
SET_CURSOR PROC
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    RET
SET_CURSOR ENDP
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV CX, 0
    MOV BX, 10
DIV_LOOP:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE DIV_LOOP
PRINT_DIGITS:
    POP DX
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    LOOP PRINT_DIGITS
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUM ENDP
UPDATE_UI PROC
    ; === SKOR ===
    MOV DH, 0
    MOV DL, 6
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    MOV DH, 0
    MOV DL, 6
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AX, [score]
    CALL PRINT_NUM
    ; === COMBO ===
    MOV DH, 1
    MOV DL, 7
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    MOV DH, 1
    MOV DL, 7
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AX, [combo]
    CALL PRINT_NUM
    ; === CAN ===
    MOV DH, 2
    MOV DL, 5
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, ' '
    MOV AH, 0Eh
    INT 10h
    MOV DH, 2
    MOV DL, 5
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV AL, [lives]
    ADD AL, '0'
    MOV AH, 0Eh
    INT 10h
    RET
UPDATE_UI ENDP
FULL_DRAW_UI PROC
    MOV DH, 0
    MOV DL, 0
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    LEA DX, m_scr
    MOV AH, 09h
    INT 21h
    MOV AX, [score]
    CALL PRINT_NUM
    MOV DH, 1
    MOV DL, 0
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    LEA DX, m_cmb
    MOV AH, 09h
    INT 21h
    MOV AX, [combo]
    CALL PRINT_NUM
    MOV DH, 2
    MOV DL, 0
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    LEA DX, m_can
    MOV AH, 09h
    INT 21h
    MOV AL, [lives]
    ADD AL, '0'
    MOV AH, 0Eh
    INT 10h
    MOV DH, 20
    MOV DL, 0
    MOV AH, 02h
    XOR BH, BH
    INT 10h
    MOV CX, 80
L_UI:
    MOV AL, '='
    MOV AH, 0Eh
    INT 10h
    LOOP L_UI
    RET
FULL_DRAW_UI ENDP
UPDATE_DELAY PROC
    PUSH AX
    MOV AX, [score]
    CMP AX, 5
    JAE SET_INSANE
    CMP AX, 3
    JAE SET_VERY_FAST
    CMP AX, 1
    JAE SET_FAST
    MOV [delay], 8
    JMP UPD_RET
SET_FAST:
    MOV [delay], 4
    JMP UPD_RET
SET_VERY_FAST:
    MOV [delay], 2
    JMP UPD_RET
SET_INSANE:
    MOV [delay], 1
UPD_RET:
    POP AX
    RET
UPDATE_DELAY ENDP
END START