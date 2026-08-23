; =============================================================
; BATTLESHIP NAVAL STRATEGY GAME - 8086 ASSEMBLY / EMU8086
; =============================================================
; Full integrated build. VGA Mode 13h (320x200,256c), INT 33h
; mouse for placement + combat, dynamic grid (5x5-15x15),
; dynamic fleet table, 3-tier computer AI (Random / Hunt-Target /
; Parity+FloodFill), scoring, victory/defeat, play again.
;
; See bottom of associated chat message for full architecture
; notes, testing checklist, and known limitations.
; =============================================================

.MODEL SMALL
.STACK 400h

; -------------------------------------------------------------
.DATA
; ---- cell state constants ----
CELL_EMPTY  EQU 0
CELL_SHIP   EQU 1
CELL_HIT    EQU 2
CELL_MISS   EQU 3

; ---- board layout (pixels) ----
gridStartX  DW 20
gridStartY  DW 40
cellSize    DW 14

; ---- core game state ----
gridSize    DB 10          ; 5..15
difficulty  DB 0           ; 0=easy 1=medium 2=hard

; ---- boards: max 15x15 = 225 cells ----
playerBoard DB 225 DUP(0)
enemyBoard  DB 225 DUP(0)

; ---- player ship records (max 6 ships) ----
pShipRow    DB 6 DUP(0)
pShipCol    DB 6 DUP(0)
pShipLen    DB 6 DUP(0)
pShipOri    DB 6 DUP(0)    ; 0=horizontal 1=vertical
pShipDmg    DB 6 DUP(0)
pShipDead   DB 6 DUP(0)

; ---- computer(enemy) ship records ----
eShipRow    DB 6 DUP(0)
eShipCol    DB 6 DUP(0)
eShipLen    DB 6 DUP(0)
eShipOri    DB 6 DUP(0)
eShipDmg    DB 6 DUP(0)
eShipDead   DB 6 DUP(0)

shipCount   DB 0

; ---- fleet table: 11 rows (grid 5..15), 7 bytes each ----
; byte0=count, byte1..6=ship lengths (0 padded)
fleetTable  DB 2,3,2,0,0,0,0      ; 5x5
            DB 3,3,2,2,0,0,0      ; 6x6
            DB 3,4,3,2,0,0,0      ; 7x7
            DB 4,4,3,2,2,0,0      ; 8x8
            DB 4,5,3,2,2,0,0      ; 9x9
            DB 5,5,4,3,3,2,0      ; 10x10
            DB 5,5,4,3,3,2,0      ; 11x11
            DB 5,5,4,3,3,2,0      ; 12x12
            DB 6,5,4,3,3,2,2      ; 13x13
            DB 6,5,4,4,3,2,2      ; 14x14
            DB 6,5,4,4,3,3,2      ; 15x15

; ---- random ----
randSeed    DW 12345

; ---- mouse ----
mouseX      DW 0
mouseY      DW 0
mouseBtn    DW 0
prevBtn     DW 0
mousePresent DB 0

; ---- placement state ----
curOrientation DB 0
hoverRow    DB 0
hoverCol    DB 0
hoverValid  DB 0

; ---- medium AI state ----
huntMode      DB 0     ; 0=HUNT 1=TARGET
firstHitRow   DB 0
firstHitCol   DB 0
curDir        DB 0FFh  ; 0=up 1=down 2=left 3=right FF=none
dirTried      DB 4 DUP(0)

; ---- hard AI state ----
parityPref    DB 0
tQueueRow     DB 20 DUP(0)
tQueueCol     DB 20 DUP(0)
qHead         DB 0
qTail         DB 0

; ---- stats (player) ----
totalAttacks  DW 0
totalHits     DW 0
totalMisses   DW 0
shipsSunkByPlayer DB 0
score         DW 0

; ---- scratch vars (used across graphics/logic helpers) ----
rX  DW 0
rY  DW 0
rW  DW 0
rH  DW 0
rColor DB 0
pxX DW 0
pxY DW 0
pxColor DB 0
tmpRow DB 0
tmpCol DB 0
tmpIndex DW 0
tmpAL DB 0
sideFlag DB 0
rowArrPtr DW 0
colArrPtr DW 0
lenArrPtr DW 0
oriArrPtr DW 0
dmgArrPtr DW 0
deadArrPtr DW 0
foundShipIdx DB 0
attackResult DB 0      ; 0=already 1=miss 2=hit 3=hit+destroyed
loopI DB 0

; ---- text strings (0-terminated, drawn via DrawText) ----
msgTitle      DB 'BATTLESHIPS',0
msgSubTitle   DB 'PRESS ANY KEY TO START',0
msgSelectGrid DB 'UP/DOWN=SIZE  ENTER=OK',0
msgGridLabel  DB 'GRID SIZE: ',0
msgSelectDiff DB '1=EASY 2=MEDIUM 3=HARD',0
msgPlaceShip  DB 'PLACE SHIP LEN ',0
msgHoriz      DB 'HORIZONTAL (RCLICK TOGGLE)',0
msgVert       DB 'VERTICAL (RCLICK TOGGLE)  ',0
msgInvalid    DB 'INVALID PLACEMENT        ',0
msgHit        DB 'HIT!            ',0
msgMiss       DB 'MISS            ',0
msgAlready    DB 'ALREADY ATTACKED',0
msgYourTurn   DB 'YOUR TURN - CLICK ENEMY CELL',0
msgCompTurn   DB 'COMPUTER TURN...            ',0
msgDestroyed  DB 'ENEMY SHIP DESTROYED!  ',0
msgYourSunk   DB 'YOUR SHIP WAS SUNK!    ',0
msgVictory    DB 'VICTORY - YOU WIN!',0
msgDefeat     DB 'DEFEAT - COMPUTER WINS',0
msgPlayAgain  DB 'PLAY AGAIN? Y/N',0
msgScoreLbl   DB 'SCORE:',0
msgHitsLbl    DB 'HITS:',0
msgMissLbl    DB 'MISSES:',0
msgAccLbl     DB 'ACCURACY:',0

numBuf DB 6,0,0,0,0,0,0   ; scratch buffer for number->text (index0=len placeholder unused)

; -------------------------------------------------------------
.CODE

; =============================================================
; MAIN
; =============================================================
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    CALL InitMouse
    CALL SetGraphicsMode
    CALL TitleScreen

GameLoop:
    CALL SelectGridSize
    CALL SelectDifficulty
    CALL InitGameState
    CALL ConfigureFleet
    CALL PlaceComputerShips
    CALL PlacePlayerShips
    CALL ShowMouseCursor

CombatLoop:
    MOV SI, OFFSET msgYourTurn
    CALL DrawEnemyCombatScreen
    CALL PlayerTurn

    CALL CheckEnemyFleetDestroyed
    CMP AL, 1
    JE PlayerWins

    MOV SI, OFFSET msgCompTurn
    CALL DrawPlayerCombatScreen
    CALL SmallDelay
    CALL ComputerTurn

    CALL CheckPlayerFleetDestroyed
    CMP AL, 1
    JE ComputerWins

    JMP CombatLoop

PlayerWins:
    CALL VictoryScreen
    JMP AfterGame
ComputerWins:
    CALL DefeatScreen
    JMP AfterGame

AfterGame:
    CALL DisplayStatistics
    CALL PlayAgainPrompt
    CMP AL, 'Y'
    JE GameLoop

    CALL HideMouseCursor
    MOV AH, 00h
    MOV AL, 03h
    INT 10h
    MOV AH, 4Ch
    INT 21h
MAIN ENDP


; =============================================================
; GRAPHICS PRIMITIVES
; =============================================================

; ---- SetGraphicsMode: enter Mode 13h ----
SetGraphicsMode PROC
    PUSH AX
    MOV AH, 00h
    MOV AL, 13h
    INT 10h
    POP AX
    RET
SetGraphicsMode ENDP

; ---- ClearScreen: fills whole screen with color in rColor ----
ClearScreen PROC
    PUSH AX
    PUSH CX
    PUSH DI
    PUSH ES
    MOV AX, 0A000h
    MOV ES, AX
    XOR DI, DI
    MOV AL, rColor
    MOV CX, 320*200
    CLD
    REP STOSB
    POP ES
    POP DI
    POP CX
    POP AX
    RET
ClearScreen ENDP

; ---- PutPixel: plots pxX,pxY with pxColor ----
PutPixel PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH DI
    PUSH ES
    CMP pxX, 0
    JL PutPixelDone
    CMP pxX, 320
    JGE PutPixelDone
    CMP pxY, 0
    JL PutPixelDone
    CMP pxY, 200
    JGE PutPixelDone
    MOV AX, 0A000h
    MOV ES, AX
    MOV AX, pxY
    MOV BX, 320
    MUL BX
    ADD AX, pxX
    MOV DI, AX
    MOV AL, pxColor
    MOV ES:[DI], AL
PutPixelDone:
    POP ES
    POP DI
    POP DX
    POP BX
    POP AX
    RET
PutPixel ENDP

; ---- DrawRect: filled rectangle at rX,rY size rW x rH, color rColor ----
DrawRect PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AL, rColor
    MOV pxColor, AL
    XOR BX, BX          ; row counter
DrawRectRowLoop:
    CMP BX, rH
    JGE DrawRectDone
    XOR CX, CX           ; col counter
DrawRectColLoop:
    CMP CX, rW
    JGE DrawRectNextRow
    MOV AX, rX
    ADD AX, CX
    MOV pxX, AX
    MOV AX, rY
    ADD AX, BX
    MOV pxY, AX
    CALL PutPixel
    INC CX
    JMP DrawRectColLoop
DrawRectNextRow:
    INC BX
    JMP DrawRectRowLoop
DrawRectDone:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawRect ENDP

; ---- DrawHLine: horizontal line rX,rY length rW color rColor ----
DrawHLine PROC
    PUSH CX
    PUSH AX
    MOV AL, rColor
    MOV pxColor, AL
    MOV AX, rY
    MOV pxY, AX
    XOR CX, CX
DrawHLineLoop:
    CMP CX, rW
    JGE DrawHLineDone
    MOV AX, rX
    ADD AX, CX
    MOV pxX, AX
    CALL PutPixel
    INC CX
    JMP DrawHLineLoop
DrawHLineDone:
    POP AX
    POP CX
    RET
DrawHLine ENDP

; ---- DrawVLine: vertical line rX,rY length rH color rColor ----
DrawVLine PROC
    PUSH CX
    PUSH AX
    MOV AL, rColor
    MOV pxColor, AL
    MOV AX, rX
    MOV pxX, AX
    XOR CX, CX
DrawVLineLoop:
    CMP CX, rH
    JGE DrawVLineDone
    MOV AX, rY
    ADD AX, CX
    MOV pxY, AX
    CALL PutPixel
    INC CX
    JMP DrawVLineLoop
DrawVLineDone:
    POP AX
    POP CX
    RET
DrawVLine ENDP

; ---- DrawText: SI=ptr to 0-terminated string, DH=char row, DL=char col, BL=color ----
DrawText PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV AH, 02h          ; set cursor position (page 0)
    MOV BH, 0
    INT 10h
    MOV BH, 0            ; page for teletype
    MOV CX, BX           ; save color temporarily (CL=color)
DrawTextLoop:
    LODSB
    CMP AL, 0
    JE DrawTextDone
    PUSH CX
    MOV BL, CL
    MOV AH, 0Eh
    INT 10h
    POP CX
    JMP DrawTextLoop
DrawTextDone:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawText ENDP

; ---- NumToStr: AX=number(0-9999) -> writes decimal digits to numBuf, SI=OFFSET numBuf on return ----
NumToStr PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV DI, OFFSET numBuf
    MOV CX, 0
    MOV BX, 10
    CMP AX, 0
    JNE NumToStrConvert
    MOV BYTE PTR [DI], '0'
    MOV BYTE PTR [DI+1], 0
    JMP NumToStrFinish
NumToStrConvert:
NumToStrDivLoop:
    CMP AX, 0
    JE NumToStrWrite
    XOR DX, DX
    DIV BX
    ADD DL, '0'
    PUSH DX
    INC CX
    JMP NumToStrDivLoop
NumToStrWrite:
    CMP CX, 0
    JE NumToStrTerm
    POP DX
    MOV [DI], DL
    INC DI
    DEC CX
    JMP NumToStrWrite
NumToStrTerm:
    MOV BYTE PTR [DI], 0
NumToStrFinish:
    MOV SI, OFFSET numBuf
    POP DX
    POP CX
    POP BX
    POP AX
    RET
NumToStr ENDP


; =============================================================
; MOUSE (INT 33h)
; =============================================================
InitMouse PROC
    PUSH AX
    XOR AX, AX
    INT 33h
    CMP AX, 0FFFFh
    JNE InitMouseAbsent
    MOV mousePresent, 1
    JMP InitMouseDone
InitMouseAbsent:
    MOV mousePresent, 0
InitMouseDone:
    POP AX
    RET
InitMouse ENDP

ShowMouseCursor PROC
    PUSH AX
    MOV AX, 1
    INT 33h
    POP AX
    RET
ShowMouseCursor ENDP

HideMouseCursor PROC
    PUSH AX
    MOV AX, 2
    INT 33h
    POP AX
    RET
HideMouseCursor ENDP

; ---- ReadMouse: fills mouseX,mouseY,mouseBtn (prevBtn kept from last call) ----
ReadMouse PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AX, mouseBtn
    MOV prevBtn, AX
    MOV AX, 3
    INT 33h
    MOV mouseX, CX
    MOV mouseY, DX
    MOV mouseBtn, BX
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ReadMouse ENDP

; ---- MouseToCell: converts mouseX,mouseY -> tmpRow,tmpCol. AL=1 if inside grid else 0 ----
MouseToCell PROC
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AL, 0
    MOV CX, mouseX
    SUB CX, gridStartX
    JL MouseToCellOut
    MOV DX, mouseY
    SUB DX, gridStartY
    JL MouseToCellOut
    ; col = CX / cellSize ; row = DX / cellSize
    MOV AX, CX
    XOR DX, DX
    MOV BX, cellSize
    DIV BX
    MOV tmpCol, AL
    MOV AX, mouseY
    SUB AX, gridStartY
    XOR DX, DX
    MOV BX, cellSize
    DIV BX
    MOV tmpRow, AL
    XOR AH, AH
    MOV AL, tmpRow
    CMP AL, gridSize
    JGE MouseToCellOut2
    MOV AL, tmpCol
    CMP AL, gridSize
    JGE MouseToCellOut2
    MOV AL, 1
    JMP MouseToCellRet
MouseToCellOut:
    MOV AL, 0
    JMP MouseToCellRet
MouseToCellOut2:
    MOV AL, 0
MouseToCellRet:
    POP DX
    POP CX
    POP BX
    RET
MouseToCell ENDP


; =============================================================
; RANDOM NUMBER GENERATOR
; =============================================================
SeedRandom PROC
    PUSH AX
    PUSH CX
    PUSH DX
    MOV AH, 00h
    INT 1Ah              ; CX:DX = tick count since midnight
    MOV randSeed, DX
    CMP randSeed, 0
    JNE SeedRandomDone
    MOV randSeed, 12345
SeedRandomDone:
    POP DX
    POP CX
    POP AX
    RET
SeedRandom ENDP

; ---- RandomNext: AX = next pseudo-random 16-bit value ----
RandomNext PROC
    PUSH DX
    PUSH BX
    MOV AX, randSeed
    MOV BX, 25173
    MUL BX               ; DX:AX = seed*25173
    ADD AX, 13849
    MOV randSeed, AX
    POP BX
    POP DX
    RET
RandomNext ENDP

; ---- RandomRange: CL=max(exclusive) -> AL = random value 0..max-1 ----
RandomRange PROC
    PUSH BX
    PUSH CX
    PUSH DX
    MOV BL, CL           ; save max
    CALL RandomNext       ; AX = random
    XOR DX, DX
    MOV DH, 0
    MOV DL, BL
    DIV DL                ; AL=quotient AH=remainder
    MOV AL, AH
    POP DX
    POP CX
    POP BX
    RET
RandomRange ENDP


; =============================================================
; GRID / INDEX HELPERS
; =============================================================
; ---- GetIndex: IN CL=row, CH=col ; OUT AX=index (row*gridSize+col) ----
GetIndex PROC
    PUSH BX
    PUSH CX
    MOV AL, CL
    MOV AH, 0
    MOV BL, gridSize
    MOV BH, 0
    MUL BL              ; AX = row*gridSize
    MOV BL, CH
    MOV BH, 0
    ADD AX, BX
    POP CX
    POP BX
    RET
GetIndex ENDP

; ---- RecalcCellSize: sets cellSize based on gridSize (140px field) ----
RecalcCellSize PROC
    PUSH AX
    PUSH BX
    PUSH DX
    MOV AX, 150
    XOR DX, DX
    MOV BL, gridSize
    MOV BH, 0
    DIV BX
    MOV cellSize, AX
    POP DX
    POP BX
    POP AX
    RET
RecalcCellSize ENDP


; =============================================================
; FLEET CONFIGURATION
; =============================================================
ConfigureFleet PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI
    MOV AL, gridSize
    SUB AL, 5
    MOV AH, 0
    MOV BX, 7
    MUL BX               ; AX = row offset into fleetTable
    MOV SI, OFFSET fleetTable
    ADD SI, AX
    MOV AL, [SI]          ; count
    MOV shipCount, AL
    INC SI                ; SI now points at the row's length list (index 1..6)
    MOV loopI, 0
ConfigureFleetLoop:
    MOV AL, loopI
    CMP AL, shipCount
    JGE ConfigureFleetDone
    MOV BL, AL
    MOV BH, 0            ; BX = zero-extended loop index (valid 16-bit index reg)
    MOV AL, [SI+BX]       ; source length for this slot
    MOV DI, OFFSET pShipLen
    ADD DI, BX
    MOV [DI], AL
    MOV DI, OFFSET eShipLen
    ADD DI, BX
    MOV [DI], AL
    INC loopI
    JMP ConfigureFleetLoop
ConfigureFleetDone:
    POP DI
    POP SI
    POP CX
    POP BX
    POP AX
    RET
ConfigureFleet ENDP


; =============================================================
; GAME STATE INIT
; =============================================================
InitGameState PROC
    PUSH AX
    PUSH CX
    PUSH DI
    CALL RecalcCellSize
    MOV DI, OFFSET playerBoard
    MOV CX, 225
    MOV AL, CELL_EMPTY
    CLD
    REP STOSB
    MOV DI, OFFSET enemyBoard
    MOV CX, 225
    MOV AL, CELL_EMPTY
    REP STOSB
    MOV totalAttacks, 0
    MOV totalHits, 0
    MOV totalMisses, 0
    MOV shipsSunkByPlayer, 0
    MOV score, 0
    MOV huntMode, 0
    MOV curDir, 0FFh
    MOV qHead, 0
    MOV qTail, 0
    MOV parityPref, 0
    POP DI
    POP CX
    POP AX
    RET
InitGameState ENDP


; =============================================================
; SHIP PLACEMENT VALIDATION / PLACEMENT
; =============================================================
; ---- ValidateShipPlacement:
;   IN: CL=row, CH=col, DL=length, DH=orientation(0=H,1=V), SI=board offset
;   OUT: AL=1 valid, AL=0 invalid ----
ValidateShipPlacement PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    MOV AL, 0
    CMP DH, 0
    JNE ValidateVert
    ; horizontal: col+len <= gridSize
    MOV BL, CH
    MOV BH, 0
    MOV AH, 0
    MOV AL, DL
    ADD BX, AX
    MOV AL, gridSize
    MOV AH, 0
    CMP BX, AX
    JG ValidateFail
    JMP ValidateCheckOverlapH
ValidateVert:
    MOV BL, CL
    MOV BH, 0
    MOV AH, 0
    MOV AL, DL
    ADD BX, AX
    MOV AL, gridSize
    MOV AH, 0
    CMP BX, AX
    JG ValidateFail
ValidateCheckOverlapV:
    MOV BL, 0           ; step index
ValidateVLoop:
    CMP BL, DL
    JGE ValidateOK
    MOV AL, CL
    ADD AL, BL
    MOV [tmpRow], AL
    MOV [tmpCol], CH
    MOV CL, [tmpRow]
    MOV CH, [tmpCol]
    CALL GetIndex
    ADD AX, SI          ; AX = absolute address (board base + index)
    MOV DI, AX
    MOV AL, [DI]         ; single-register addressing is always valid
    CMP AL, CELL_EMPTY
    JNE ValidateFail
    MOV CL, [tmpRow]
    MOV CH, [tmpCol]
    INC BL
    JMP ValidateVLoop
ValidateCheckOverlapH:
    MOV BL, 0
ValidateHLoop:
    CMP BL, DL
    JGE ValidateOK
    MOV AL, CH
    ADD AL, BL
    MOV [tmpCol], AL
    MOV [tmpRow], CL
    MOV CL, [tmpRow]
    MOV CH, [tmpCol]
    CALL GetIndex
    ADD AX, SI
    MOV DI, AX
    MOV AL, [DI]
    CMP AL, CELL_EMPTY
    JNE ValidateFail
    MOV CL, [tmpRow]
    MOV CH, [tmpCol]
    INC BL
    JMP ValidateHLoop
ValidateOK:
    MOV AL, 1
    JMP ValidateExit
ValidateFail:
    MOV AL, 0
ValidateExit:
    POP DI
    POP DX
    POP CX
    POP BX
    RET
ValidateShipPlacement ENDP

; ---- PlaceShipOnBoard:
;   IN: CL=row, CH=col, DL=length, DH=orientation, SI=board offset,
;       BL=shipIndex, sideFlag: 0=player 1=enemy (selects record arrays) ----
PlaceShipOnBoard PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH DI
    CMP sideFlag, 0
    JE PlaceUsePlayerArr
    MOV rowArrPtr, OFFSET eShipRow
    MOV colArrPtr, OFFSET eShipCol
    MOV lenArrPtr, OFFSET eShipLen
    MOV oriArrPtr, OFFSET eShipOri
    JMP PlaceStoreRecord
PlaceUsePlayerArr:
    MOV rowArrPtr, OFFSET pShipRow
    MOV colArrPtr, OFFSET pShipCol
    MOV lenArrPtr, OFFSET pShipLen
    MOV oriArrPtr, OFFSET pShipOri
PlaceStoreRecord:
    MOV DI, rowArrPtr
    MOV AL, BL
    MOV AH, 0
    MOV BH, 0
    ADD DI, AX
    MOV [DI], CL
    MOV DI, colArrPtr
    ADD DI, AX
    MOV [DI], CH
    MOV DI, oriArrPtr
    ADD DI, AX
    MOV [DI], DH
    ; mark cells
    MOV AL, 0            ; step
PlaceStepLoop:
    CMP AL, DL
    JGE PlaceDone
    MOV tmpAL, AL
    CMP DH, 0
    JNE PlaceStepVert
    MOV AL, CH
    ADD AL, tmpAL
    MOV CH, AL
    JMP PlaceStepMark
PlaceStepVert:
    MOV AL, CL
    ADD AL, tmpAL
    MOV CL, AL
PlaceStepMark:
    PUSH CX
    CALL GetIndex
    MOV DI, AX
    MOV BYTE PTR [SI+DI], CELL_SHIP
    POP CX
    MOV AL, tmpAL
    INC AL
    MOV tmpAL, AL
    ; restore original row/col for next iteration base calc
    JMP PlaceRestoreCoord
PlaceRestoreCoord:
    JMP PlaceStepLoopCont
PlaceStepLoopCont:
    MOV AL, tmpAL
    JMP PlaceStepLoop
PlaceDone:
    POP DI
    POP DX
    POP CX
    POP AX
    RET
PlaceShipOnBoard ENDP


; =============================================================
; COMPUTER SHIP PLACEMENT (RANDOM)
; =============================================================
PlaceComputerShips PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV sideFlag, 1
    MOV SI, OFFSET enemyBoard
    MOV BL, 0             ; ship index
PlaceCompShipLoop:
    CMP BL, shipCount
    JGE PlaceCompDone
    MOV DI, OFFSET pShipLen   ; reuse: lengths identical both sides (eShipLen holds it)
    MOV DI, OFFSET eShipLen
    MOV AL, BL
    MOV AH, 0
    ADD DI, AX
    MOV DL, [DI]           ; length
PlaceCompRetry:
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpRow, AL
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpCol, AL
    MOV CL, 2
    CALL RandomRange
    MOV DH, AL             ; orientation
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL ValidateShipPlacement
    CMP AL, 1
    JNE PlaceCompRetry
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL PlaceShipOnBoard
    INC BL
    JMP PlaceCompShipLoop
PlaceCompDone:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PlaceComputerShips ENDP


; =============================================================
; PLAYER SHIP PLACEMENT (MOUSE-DRIVEN)
; =============================================================
PlacePlayerShips PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV sideFlag, 0
    MOV BL, 0
PlacePlayerLoop:
    CMP BL, shipCount
    JGE PlacePlayerDone
    MOV curOrientation, 0
    MOV DI, OFFSET pShipLen
    MOV AL, BL
    MOV AH, 0
    ADD DI, AX
    MOV DL, [DI]
    MOV [tmpAL], DL        ; store current ship length in tmpAL for redraw use

PlacePlaceThisShip:
    CALL DrawPlacementScreen
    CALL ReadMouse
    CALL MouseToCell

    ; right-click toggles orientation (edge-detected)
    MOV AX, mouseBtn
    AND AX, 2
    CMP AX, 0
    JE PlaceSkipToggle
    MOV AX, prevBtn
    AND AX, 2
    CMP AX, 0
    JNE PlaceSkipToggle
    XOR curOrientation, 1
PlaceSkipToggle:

    CALL MouseToCell
    CMP AL, 0
    JE PlaceLoopAgain

    MOV AL, tmpRow
    MOV hoverRow, AL
    MOV AL, tmpCol
    MOV hoverCol, AL

    ; left-click edge = confirm
    MOV AX, mouseBtn
    AND AX, 1
    CMP AX, 0
    JE PlaceLoopAgain
    MOV AX, prevBtn
    AND AX, 1
    CMP AX, 0
    JNE PlaceLoopAgain

    ; attempt placement
    MOV CL, tmpRow
    MOV CH, tmpCol
    MOV DH, curOrientation
    MOV DL, pShipLen[BX]
    MOV SI, OFFSET playerBoard
    CALL ValidateShipPlacement
    CMP AL, 1
    JNE PlaceInvalidMsg
    MOV CL, tmpRow
    MOV CH, tmpCol
    MOV DH, curOrientation
    MOV DL, pShipLen[BX]
    CALL PlaceShipOnBoard
    JMP PlaceNextShip

PlaceInvalidMsg:
    MOV DH, 22
    MOV DL, 5
    MOV BL2Save, BL
    MOV BL, 12
    MOV SI, OFFSET msgInvalid
    CALL DrawText
    CALL SmallDelay
    MOV BL, BL2Save
    JMP PlaceLoopAgain

PlaceLoopAgain:
    JMP PlacePlaceThisShip

PlaceNextShip:
    INC BL
    JMP PlacePlayerLoop
PlacePlayerDone:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PlacePlayerShips ENDP

BL2Save DB 0

; ---- DrawPlacementScreen: draws own board + ship preview at hover cell ----
DrawPlacementScreen PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV rColor, 0
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect

    MOV DH, 1
    MOV DL, 12
    MOV BL, 14
    MOV SI, OFFSET msgTitle
    CALL DrawText

    MOV DH, 3
    MOV DL, 1
    MOV BL, 11
    MOV SI, OFFSET msgPlaceShip
    CALL DrawText

    MOV SI, OFFSET playerBoard
    MOV DL, 0             ; hideShips=0 (show own ships)
    CALL DrawBoard

    ; hover preview
    CALL ReadMouse
    CALL MouseToCell
    CMP AL, 0
    JE DrawPlacementSkipPreview

    MOV DI, OFFSET pShipLen
    ; we need current ship length; caller stored it via BX index prior to call,
    ; but BX is not preserved across ReadMouse; recompute is not possible here,
    ; so length is passed via tmpAL set by caller before entering the loop.
    MOV DL, tmpAL          ; length
    MOV DH, curOrientation
    MOV CL, tmpRow
    MOV CH, tmpCol
    MOV SI, OFFSET playerBoard
    CALL ValidateShipPlacement
    MOV hoverValid, AL

    MOV BL, 0
DrawPreviewLoop:
    CMP BL, tmpAL
    JGE DrawPlacementSkipPreview
    CMP curOrientation, 0
    JNE DrawPreviewVert
    ; rX = gridStartX + (col+step)*cellSize
    MOV AL, tmpCol
    ADD AL, BL
    MOV AH, 0
    MUL cellSize
    ADD AX, gridStartX
    MOV rX, AX
    ; rY = gridStartY + row*cellSize (row unchanged for horizontal ships)
    MOV AL, tmpRow
    MOV AH, 0
    MUL cellSize
    ADD AX, gridStartY
    MOV rY, AX
    JMP DrawPreviewCell
DrawPreviewVert:
    MOV AL, tmpCol
    MOV AH, 0
    MUL cellSize
    ADD AX, gridStartX
    MOV rX, AX
    MOV AL, tmpRow
    ADD AL, BL
    MOV AH, 0
    MUL cellSize
    ADD AX, gridStartY
    MOV rY, AX
DrawPreviewCell:
    MOV AX, cellSize
    SUB AX, 1
    MOV rW, AX
    MOV rH, AX
    CMP hoverValid, 1
    JE DrawPreviewGreen
    MOV rColor, 4
    JMP DrawPreviewDo
DrawPreviewGreen:
    MOV rColor, 10
DrawPreviewDo:
    CALL DrawRect
    INC BL
    JMP DrawPreviewLoop

DrawPlacementSkipPreview:
    MOV DH, 24
    MOV DL, 1
    MOV BL, 15
    CMP curOrientation, 0
    JNE DrawPlacementVertMsg
    MOV SI, OFFSET msgHoriz
    JMP DrawPlacementOriMsg
DrawPlacementVertMsg:
    MOV SI, OFFSET msgVert
DrawPlacementOriMsg:
    CALL DrawText

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawPlacementScreen ENDP

; ---- DrawBoard: SI=board offset, DL=hideShips(1=hide) ----
DrawBoard PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV BL, DL             ; save hideShips flag in BL
    MOV tmpRow, 0
DrawBoardRowLoop:
    MOV AL, tmpRow
    CMP AL, gridSize
    JGE DrawBoardDone
    MOV tmpCol, 0
DrawBoardColLoop:
    MOV AL, tmpCol
    CMP AL, gridSize
    JGE DrawBoardNextRow

    MOV CL, tmpRow
    MOV CH, tmpCol
    PUSH BX
    CALL GetIndex
    POP BX
    MOV DI, AX
    MOV AL, [SI+DI]

    CMP AL, CELL_EMPTY
    JNE DrawBoardCheckShip
    MOV rColor, 1
    JMP DrawBoardHaveColor
DrawBoardCheckShip:
    CMP AL, CELL_SHIP
    JNE DrawBoardCheckHit
    CMP BL, 1
    JE DrawBoardHideAsWater
    MOV rColor, 7
    JMP DrawBoardHaveColor
DrawBoardHideAsWater:
    MOV rColor, 1
    JMP DrawBoardHaveColor
DrawBoardCheckHit:
    CMP AL, CELL_HIT
    JNE DrawBoardMiss
    MOV rColor, 4
    JMP DrawBoardHaveColor
DrawBoardMiss:
    MOV rColor, 8
DrawBoardHaveColor:
    PUSH AX
    MOV AL, tmpCol
    MOV AH, 0
    MUL cellSize
    ADD AX, gridStartX
    MOV rX, AX
    MOV AL, tmpRow
    MOV AH, 0
    MUL cellSize
    ADD AX, gridStartY
    MOV rY, AX
    MOV AX, cellSize
    SUB AX, 1
    MOV rW, AX
    MOV rH, AX
    CALL DrawRect
    POP AX

    MOV AL, tmpCol
    INC AL
    MOV tmpCol, AL
    JMP DrawBoardColLoop
DrawBoardNextRow:
    MOV AL, tmpRow
    INC AL
    MOV tmpRow, AL
    JMP DrawBoardRowLoop
DrawBoardDone:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawBoard ENDP


; =============================================================
; ATTACK PROCESSING
; =============================================================
; ---- FindShipOwner: IN DL=side(0=player,1=enemy) CL=row CH=col
;      OUT AL=shipIndex or 0FFh ----
FindShipOwner PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    CMP DL, 0
    JE FindUsePlayer
    MOV rowArrPtr, OFFSET eShipRow
    MOV colArrPtr, OFFSET eShipCol
    MOV lenArrPtr, OFFSET eShipLen
    MOV oriArrPtr, OFFSET eShipOri
    JMP FindStart
FindUsePlayer:
    MOV rowArrPtr, OFFSET pShipRow
    MOV colArrPtr, OFFSET pShipCol
    MOV lenArrPtr, OFFSET pShipLen
    MOV oriArrPtr, OFFSET pShipOri
FindStart:
    MOV BL, 0
FindLoop:
    CMP BL, shipCount
    JGE FindNotFound
    MOV SI, rowArrPtr
    MOV AL, BL
    MOV AH, 0
    ADD SI, AX
    MOV AL, [SI]           ; ship start row
    MOV tmpRow, AL
    MOV SI, colArrPtr
    ADD SI, AX
    MOV AL, [SI]
    MOV tmpCol, AL
    MOV SI, lenArrPtr
    ADD SI, AX
    MOV DL, [SI]            ; length
    MOV SI, oriArrPtr
    ADD SI, AX
    MOV DH, [SI]            ; orientation

    MOV AL, 0               ; step
FindStepLoop:
    CMP AL, DL
    JGE FindNextShip
    CMP DH, 0
    JNE FindStepVert
    MOV AH, tmpRow
    CMP CL, AH
    JNE FindStepAdvance
    MOV AH, tmpCol
    ADD AH, AL
    CMP CH, AH
    JE FindMatch
    JMP FindStepAdvance
FindStepVert:
    MOV AH, tmpCol
    CMP CH, AH
    JNE FindStepAdvance
    MOV AH, tmpRow
    ADD AH, AL
    CMP CL, AH
    JE FindMatch
FindStepAdvance:
    INC AL
    JMP FindStepLoop
FindNextShip:
    INC BL
    JMP FindLoop
FindMatch:
    MOV AL, BL
    JMP FindDone
FindNotFound:
    MOV AL, 0FFh
FindDone:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
FindShipOwner ENDP

; ---- ProcessAttack: IN CL=row,CH=col, SI=targetBoard, DL=side(owner of ships being hit)
;      OUT AL=attackResult (0=already,1=miss,2=hit,3=hit+destroyed) ----
ProcessAttack PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH DI
    PUSH SI
    PUSH CX
    CALL GetIndex
    MOV DI, AX
    POP CX
    MOV AL, [SI+DI]
    CMP AL, CELL_HIT
    JE ProcAlready
    CMP AL, CELL_MISS
    JE ProcAlready
    CMP AL, CELL_SHIP
    JE ProcHit
    MOV BYTE PTR [SI+DI], CELL_MISS
    MOV attackResult, 1
    JMP ProcDone
ProcHit:
    MOV BYTE PTR [SI+DI], CELL_HIT
    PUSH DX
    CALL FindShipOwner
    MOV foundShipIdx, AL
    POP DX
    CMP foundShipIdx, 0FFh
    JE ProcHitNoOwner
    CMP DL, 0
    JE ProcHitPlayerArrays
    MOV dmgArrPtr, OFFSET eShipDmg
    MOV lenArrPtr, OFFSET eShipLen
    MOV deadArrPtr, OFFSET eShipDead
    JMP ProcHitUpdateDmg
ProcHitPlayerArrays:
    MOV dmgArrPtr, OFFSET pShipDmg
    MOV lenArrPtr, OFFSET pShipLen
    MOV deadArrPtr, OFFSET pShipDead
ProcHitUpdateDmg:
    MOV DI, dmgArrPtr
    MOV AL, foundShipIdx
    MOV AH, 0
    ADD DI, AX
    MOV AL, [DI]
    INC AL
    MOV [DI], AL
    MOV BX, DI              ; save dmg ptr
    MOV DI, lenArrPtr
    ADD DI, AX
    ; AX got overwritten by INC path? recompute index
    MOV DI, lenArrPtr
    MOV AL, foundShipIdx
    MOV AH, 0
    ADD DI, AX
    MOV DL, [DI]             ; length
    MOV DI, dmgArrPtr
    ADD DI, AX
    MOV DH, [DI]              ; damage
    CMP DH, DL
    JL ProcHitOnly
    MOV DI, deadArrPtr
    ADD DI, AX
    MOV BYTE PTR [DI], 1
    MOV attackResult, 3
    JMP ProcDone
ProcHitOnly:
    MOV attackResult, 2
    JMP ProcDone
ProcHitNoOwner:
    MOV attackResult, 2
    JMP ProcDone
ProcAlready:
    MOV attackResult, 0
ProcDone:
    MOV AL, attackResult
    POP SI
    POP DI
    POP DX
    POP CX
    POP BX
    RET
ProcessAttack ENDP


; =============================================================
; PLAYER TURN (mouse attack on enemy board)
; =============================================================
PlayerTurn PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH SI
PlayerTurnWait:
    CALL ReadMouse
    CALL MouseToCell
    CMP AL, 0
    JE PlayerTurnWait

    MOV AX, mouseBtn
    AND AX, 1
    CMP AX, 0
    JE PlayerTurnWait
    MOV AX, prevBtn
    AND AX, 1
    CMP AX, 0
    JNE PlayerTurnWait

    MOV CL, tmpRow
    MOV CH, tmpCol
    MOV SI, OFFSET enemyBoard
    MOV DL, 1              ; ships being hit belong to enemy
    CALL ProcessAttack

    INC totalAttacks
    CMP AL, 0
    JE PlayerTurnAlready
    CMP AL, 1
    JE PlayerTurnMiss
    ; hit or hit+destroyed
    INC totalHits
    ADD score, 10
    CMP AL, 3
    JNE PlayerTurnDone
    INC shipsSunkByPlayer
    ADD score, 25
    JMP PlayerTurnDone
PlayerTurnMiss:
    INC totalMisses
    JMP PlayerTurnDone
PlayerTurnAlready:
    JMP PlayerTurnWait
PlayerTurnDone:
    POP SI
    POP DX
    POP CX
    POP AX
    RET
PlayerTurn ENDP


; =============================================================
; COMPUTER TURN DISPATCH
; =============================================================
ComputerTurn PROC
    PUSH AX
    CMP difficulty, 0
    JE CallEasy
    CMP difficulty, 1
    JE CallMedium
    CALL HardAI
    JMP ComputerTurnDone
CallEasy:
    CALL EasyAI
    JMP ComputerTurnDone
CallMedium:
    CALL MediumAI
ComputerTurnDone:
    POP AX
    RET
ComputerTurn ENDP

; ---- IsAttacked: CL=row,CH=col -> AL=1 if playerBoard cell already HIT/MISS ----
IsAttacked PROC
    PUSH BX
    PUSH CX
    PUSH SI
    CALL GetIndex
    MOV BX, AX
    MOV SI, OFFSET playerBoard
    MOV AL, [SI+BX]
    CMP AL, CELL_HIT
    JE IsAttackedYes
    CMP AL, CELL_MISS
    JE IsAttackedYes
    MOV AL, 0
    JMP IsAttackedRet
IsAttackedYes:
    MOV AL, 1
IsAttackedRet:
    POP SI
    POP CX
    POP BX
    RET
IsAttacked ENDP

; ---- CompAttack: CL=row,CH=col -> attacks playerBoard, updates AL=result ----
CompAttack PROC
    PUSH CX
    PUSH DX
    PUSH SI
    MOV SI, OFFSET playerBoard
    MOV DL, 0                ; ships being hit belong to player
    CALL ProcessAttack
    POP SI
    POP DX
    POP CX
    RET
CompAttack ENDP

; -------------------------------------------------------------
; EASY AI: pure random search
; -------------------------------------------------------------
EasyAI PROC
    PUSH AX
    PUSH CX
EasyRetry:
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpRow, AL
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpCol, AL
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 1
    JE EasyRetry
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL CompAttack
    POP CX
    POP AX
    RET
EasyAI ENDP

; -------------------------------------------------------------
; MEDIUM AI: HUNT / TARGET state machine
; -------------------------------------------------------------
MediumAI PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    CMP huntMode, 0
    JE MediumHunt
    JMP MediumTarget

MediumHunt:
MediumHuntRetry:
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpRow, AL
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpCol, AL
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 1
    JE MediumHuntRetry
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL CompAttack
    MOV BL, AL
    CMP BL, 2
    JE MediumHuntGotHit
    CMP BL, 3
    JE MediumHuntGotHit
    JMP MediumAIDone
MediumHuntGotHit:
    MOV huntMode, 1
    MOV AL, tmpRow
    MOV firstHitRow, AL
    MOV AL, tmpCol
    MOV firstHitCol, AL
    MOV curDir, 0FFh
    MOV dirTried, 0
    MOV dirTried+1, 0
    MOV dirTried+2, 0
    MOV dirTried+3, 0
    CMP BL, 3
    JNE MediumAIDone
    MOV huntMode, 0
    JMP MediumAIDone

MediumTarget:
    CMP curDir, 0FFh
    JNE MediumTargetContinueDir
    ; try each untried direction from firstHit
    MOV BX, 0
MediumTryDirLoop:
    CMP BX, 4
    JGE MediumTargetGiveUp
    MOV AL, dirTried
    MOV DI, BX
    CMP BYTE PTR [dirTried+DI], 1
    JE MediumTryDirNext
    CALL MediumComputeDirCell    ; BX=direction -> tmpRow,tmpCol ; AL=1 valid
    CMP AL, 0
    JE MediumTryDirSkipInvalid
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 1
    JE MediumTryDirSkipInvalid
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL CompAttack
    MOV DH, AL
    MOV AL, BL
    MOV curDir, AL         ; remember direction attempted
    CMP DH, 2
    JE MediumTargetHitSetDir
    CMP DH, 3
    JE MediumTargetHitDestroyed
    ; miss - mark tried, keep curDir=FF to try next direction next call
    MOV DI, BX
    MOV BYTE PTR [dirTried+DI], 1
    MOV curDir, 0FFh
    JMP MediumAIDone
MediumTargetHitSetDir:
    JMP MediumAIDone
MediumTargetHitDestroyed:
    MOV huntMode, 0
    MOV curDir, 0FFh
    JMP MediumAIDone
MediumTryDirSkipInvalid:
    MOV DI, BX
    MOV BYTE PTR [dirTried+DI], 1
MediumTryDirNext:
    INC BX
    JMP MediumTryDirLoop
MediumTargetGiveUp:
    MOV huntMode, 0
    MOV curDir, 0FFh
    JMP MediumAIDone

MediumTargetContinueDir:
    MOV BL, curDir
    CALL MediumComputeDirCellFromLast
    CMP AL, 0
    JE MediumTargetContDirFail
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 1
    JE MediumTargetContDirFail
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL CompAttack
    MOV DH, AL
    CMP DH, 2
    JE MediumAIDone
    CMP DH, 3
    JE MediumTargetContDestroyed
    JMP MediumTargetContDirFail
MediumTargetContDestroyed:
    MOV huntMode, 0
    MOV curDir, 0FFh
    JMP MediumAIDone
MediumTargetContDirFail:
    MOV curDir, 0FFh
    JMP MediumAIDone

MediumAIDone:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
MediumAI ENDP

; ---- MediumComputeDirCell: BX=dir(0up,1down,2left,3right) from firstHit -> tmpRow,tmpCol,AL=1 if in-bounds ----
MediumComputeDirCell PROC
    PUSH BX
    MOV AL, firstHitRow
    MOV tmpRow, AL
    MOV AL, firstHitCol
    MOV tmpCol, AL
    CMP BX, 0
    JE MDirUp
    CMP BX, 1
    JE MDirDown
    CMP BX, 2
    JE MDirLeft
    JMP MDirRight
MDirUp:
    CMP tmpRow, 0
    JE MDirInvalid
    DEC tmpRow
    JMP MDirValid
MDirDown:
    MOV AL, tmpRow
    INC AL
    CMP AL, gridSize
    JGE MDirInvalid
    MOV tmpRow, AL
    JMP MDirValid
MDirLeft:
    CMP tmpCol, 0
    JE MDirInvalid
    DEC tmpCol
    JMP MDirValid
MDirRight:
    MOV AL, tmpCol
    INC AL
    CMP AL, gridSize
    JGE MDirInvalid
    MOV tmpCol, AL
MDirValid:
    MOV AL, 1
    JMP MDirRet
MDirInvalid:
    MOV AL, 0
MDirRet:
    POP BX
    RET
MediumComputeDirCell ENDP

; ---- MediumComputeDirCellFromLast: steps one more cell in curDir from the
;      LAST attacked coordinate (tmpRow/tmpCol as left by previous call) ----
MediumComputeDirCellFromLast PROC
    PUSH BX
    MOV BX, 0
    MOV BL, curDir
    CMP BL, 0
    JE MLastUp
    CMP BL, 1
    JE MLastDown
    CMP BL, 2
    JE MLastLeft
    JMP MLastRight
MLastUp:
    CMP tmpRow, 0
    JE MLastInvalid
    DEC tmpRow
    JMP MLastValid
MLastDown:
    MOV AL, tmpRow
    INC AL
    CMP AL, gridSize
    JGE MLastInvalid
    MOV tmpRow, AL
    JMP MLastValid
MLastLeft:
    CMP tmpCol, 0
    JE MLastInvalid
    DEC tmpCol
    JMP MLastValid
MLastRight:
    MOV AL, tmpCol
    INC AL
    CMP AL, gridSize
    JGE MLastInvalid
    MOV tmpCol, AL
MLastValid:
    MOV AL, 1
    JMP MLastRet
MLastInvalid:
    MOV AL, 0
MLastRet:
    POP BX
    RET
MediumComputeDirCellFromLast ENDP


; -------------------------------------------------------------
; HARD AI: PARITY SEARCH + FLOOD-FILL TARGET QUEUE
; -------------------------------------------------------------
HardAI PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AL, qHead
    CMP AL, qTail
    JNE HardProcessQueue
    JMP HardParitySearch

HardProcessQueue:
    MOV BL, qHead
    MOV AL, tQueueRow[BX]
    MOV tmpRow, AL
    MOV AL, tQueueCol[BX]
    MOV tmpCol, AL
    INC qHead
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 1
    JE HardAIDone            ; skip; will be resolved next call
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL CompAttack
    CMP AL, 2
    JE HardEnqueueNeighbors
    CMP AL, 3
    JE HardShipDestroyed
    JMP HardAIDone

HardEnqueueNeighbors:
    MOV AL, tmpRow
    MOV firstHitRow, AL
    MOV AL, tmpCol
    MOV firstHitCol, AL
    CALL HardPushNeighbors
    JMP HardAIDone

HardShipDestroyed:
    MOV qHead, 0
    MOV qTail, 0
    JMP HardAIDone

HardParitySearch:
    MOV BX, 0
HardParityTryLoop:
    CMP BX, 400
    JGE HardParityFallback
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpRow, AL
    MOV CL, gridSize
    CALL RandomRange
    MOV tmpCol, AL
    MOV AL, tmpRow
    ADD AL, tmpCol
    AND AL, 1
    CMP AL, parityPref
    JNE HardParityTryNext
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 1
    JE HardParityTryNext
    JMP HardParityFoundCell
HardParityTryNext:
    INC BX
    JMP HardParityTryLoop
HardParityFallback:
    ; parity pool likely exhausted; flip preference and try any unattacked cell
    XOR parityPref, 1
    MOV tmpRow, 0
HardFallbackRowLoop:
    MOV AL, tmpRow
    CMP AL, gridSize
    JGE HardAIDone
    MOV tmpCol, 0
HardFallbackColLoop:
    MOV AL, tmpCol
    CMP AL, gridSize
    JGE HardFallbackNextRow
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked
    CMP AL, 0
    JE HardParityFoundCell
    MOV AL, tmpCol
    INC AL
    MOV tmpCol, AL
    JMP HardFallbackColLoop
HardFallbackNextRow:
    MOV AL, tmpRow
    INC AL
    MOV tmpRow, AL
    JMP HardFallbackRowLoop

HardParityFoundCell:
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL CompAttack
    CMP AL, 2
    JE HardEnqueueNeighbors
    CMP AL, 3
    JE HardShipDestroyed
    JMP HardAIDone

HardAIDone:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
HardAI ENDP

; ---- HardPushNeighbors: pushes valid, unattacked up/down/left/right
;      neighbors of tmpRow,tmpCol onto the flood-fill target queue ----
HardPushNeighbors PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    MOV BX, 0
HardPushLoop:
    CMP BX, 4
    JGE HardPushDone
    CALL MediumComputeDirCell     ; reuses dir helper; centers on firstHitRow/Col
    CMP AL, 0
    JE HardPushSkip
    MOV CL, tmpRow
    MOV CH, tmpCol
    CALL IsAttacked                ; preserves BX internally, safe to call here
    CMP AL, 1
    JE HardPushSkip
    MOV AL, qTail
    MOV AH, 0
    MOV SI, AX                     ; SI = zero-extended qTail (valid index register)
    MOV AL, tmpRow
    MOV tQueueRow[SI], AL
    MOV AL, tmpCol
    MOV tQueueCol[SI], AL
    INC qTail
    CMP qTail, 20
    JL HardPushSkip
    MOV qTail, 0
HardPushSkip:
    INC BX
    JMP HardPushLoop
HardPushDone:
    POP SI
    POP CX
    POP BX
    POP AX
    RET
HardPushNeighbors ENDP


; =============================================================
; VICTORY CHECKS
; =============================================================
; ---- CheckEnemyFleetDestroyed: AL=1 if all eShipDead==1 ----
CheckEnemyFleetDestroyed PROC
    PUSH BX
    MOV BL, 0
CheckEnemyLoop:
    CMP BL, shipCount
    JGE CheckEnemyAllDead
    MOV AL, BL
    MOV AH, 0
    CMP BYTE PTR [eShipDead+BX], 1
    JNE CheckEnemyNotAll
    INC BL
    JMP CheckEnemyLoop
CheckEnemyAllDead:
    MOV AL, 1
    JMP CheckEnemyDone
CheckEnemyNotAll:
    MOV AL, 0
CheckEnemyDone:
    POP BX
    RET
CheckEnemyFleetDestroyed ENDP

CheckPlayerFleetDestroyed PROC
    PUSH BX
    MOV BL, 0
CheckPlayerLoop:
    CMP BL, shipCount
    JGE CheckPlayerAllDead
    CMP BYTE PTR [pShipDead+BX], 1
    JNE CheckPlayerNotAll
    INC BL
    JMP CheckPlayerLoop
CheckPlayerAllDead:
    MOV AL, 1
    JMP CheckPlayerDone
CheckPlayerNotAll:
    MOV AL, 0
CheckPlayerDone:
    POP BX
    RET
CheckPlayerFleetDestroyed ENDP


; =============================================================
; SCREENS
; =============================================================
TitleScreen PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV rColor, 1
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 10
    MOV DL, 13
    MOV BL, 14
    MOV SI, OFFSET msgTitle
    CALL DrawText
    MOV DH, 13
    MOV DL, 8
    MOV BL, 15
    MOV SI, OFFSET msgSubTitle
    CALL DrawText
    MOV AH, 00h
    INT 16h
    POP SI
    POP DX
    POP AX
    RET
TitleScreen ENDP

; ---- SelectGridSize: keyboard UP/DOWN arrows change gridSize 5-15, ENTER confirms ----
SelectGridSize PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV gridSize, 10
SelectGridLoop:
    MOV rColor, 0
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 8
    MOV DL, 6
    MOV BL, 11
    MOV SI, OFFSET msgSelectGrid
    CALL DrawText
    MOV DH, 11
    MOV DL, 12
    MOV BL, 14
    MOV SI, OFFSET msgGridLabel
    CALL DrawText
    MOV AL, gridSize
    MOV AH, 0
    CALL NumToStr
    MOV DH, 11
    MOV DL, 23
    MOV BL, 14
    CALL DrawText

    MOV AH, 00h
    INT 16h
    CMP AL, 0Dh
    JE SelectGridDone
    CMP AH, 48h            ; up arrow
    JE SelectGridUp
    CMP AH, 50h            ; down arrow
    JE SelectGridDown
    JMP SelectGridLoop
SelectGridUp:
    CMP gridSize, 15
    JGE SelectGridLoop
    INC gridSize
    JMP SelectGridLoop
SelectGridDown:
    CMP gridSize, 5
    JLE SelectGridLoop
    DEC gridSize
    JMP SelectGridLoop
SelectGridDone:
    POP SI
    POP DX
    POP AX
    RET
SelectGridSize ENDP

; ---- SelectDifficulty: press 1/2/3 ----
SelectDifficulty PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV rColor, 0
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 10
    MOV DL, 6
    MOV BL, 11
    MOV SI, OFFSET msgSelectDiff
    CALL DrawText
SelectDiffWait:
    MOV AH, 00h
    INT 16h
    CMP AL, '1'
    JE SelectDiffEasy
    CMP AL, '2'
    JE SelectDiffMed
    CMP AL, '3'
    JE SelectDiffHard
    JMP SelectDiffWait
SelectDiffEasy:
    MOV difficulty, 0
    JMP SelectDiffDone
SelectDiffMed:
    MOV difficulty, 1
    JMP SelectDiffDone
SelectDiffHard:
    MOV difficulty, 2
SelectDiffDone:
    POP SI
    POP DX
    POP AX
    RET
SelectDifficulty ENDP

; ---- DrawEnemyCombatScreen: SI=status message, draws enemy board (ships hidden) ----
DrawEnemyCombatScreen PROC
    PUSH AX
    PUSH DX
    PUSH BX
    PUSH SI
    MOV BX, SI
    MOV rColor, 0
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 1
    MOV DL, 12
    MOV BL, 14
    MOV SI, OFFSET msgEnemyWaters
    CALL DrawTextSafe
    MOV SI, OFFSET enemyBoard
    MOV DL, 1
    CALL DrawBoard
    CALL DrawStatsBar
    MOV DH, 24
    MOV DL, 1
    MOV BL, 15
    MOV SI, BX
    CALL DrawText
    POP SI
    POP BX
    POP DX
    POP AX
    RET
DrawEnemyCombatScreen ENDP

msgEnemyWaters DB 'ENEMY WATERS',0
msgYourFleet DB 'YOUR FLEET',0

DrawTextSafe PROC
    CALL DrawText
    RET
DrawTextSafe ENDP

DrawPlayerCombatScreen PROC
    PUSH AX
    PUSH DX
    PUSH BX
    PUSH SI
    MOV BX, SI
    MOV rColor, 0
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 1
    MOV DL, 14
    MOV BL, 14
    MOV SI, OFFSET msgYourFleet
    CALL DrawText
    MOV SI, OFFSET playerBoard
    MOV DL, 0
    CALL DrawBoard
    CALL DrawStatsBar
    MOV DH, 24
    MOV DL, 1
    MOV BL, 15
    MOV SI, BX
    CALL DrawText
    POP SI
    POP BX
    POP DX
    POP AX
    RET
DrawPlayerCombatScreen ENDP

; ---- DrawStatsBar: draws hits/misses/score on right side text rows ----
DrawStatsBar PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV DH, 3
    MOV DL, 22
    MOV BL, 10
    MOV SI, OFFSET msgHitsLbl
    CALL DrawText
    MOV AX, totalHits
    CALL NumToStr
    MOV DH, 3
    MOV DL, 30
    CALL DrawText

    MOV DH, 4
    MOV DL, 22
    MOV BL, 12
    MOV SI, OFFSET msgMissLbl
    CALL DrawText
    MOV AX, totalMisses
    CALL NumToStr
    MOV DH, 4
    MOV DL, 30
    CALL DrawText

    MOV DH, 5
    MOV DL, 22
    MOV BL, 14
    MOV SI, OFFSET msgScoreLbl
    CALL DrawText
    MOV AX, score
    CALL NumToStr
    MOV DH, 5
    MOV DL, 30
    CALL DrawText
    POP SI
    POP DX
    POP AX
    RET
DrawStatsBar ENDP

VictoryScreen PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV rColor, 2
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 10
    MOV DL, 9
    MOV BL, 14
    MOV SI, OFFSET msgVictory
    CALL DrawText
    ADD score, 100
    MOV AH, 00h
    INT 16h
    POP SI
    POP DX
    POP AX
    RET
VictoryScreen ENDP

DefeatScreen PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV rColor, 4
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect
    MOV DH, 10
    MOV DL, 8
    MOV BL, 15
    MOV SI, OFFSET msgDefeat
    CALL DrawText
    MOV AH, 00h
    INT 16h
    POP SI
    POP DX
    POP AX
    RET
DefeatScreen ENDP

DisplayStatistics PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI
    MOV rColor, 0
    MOV rX, 0
    MOV rY, 0
    MOV rW, 320
    MOV rH, 200
    CALL DrawRect

    MOV DH, 4
    MOV DL, 10
    MOV BL, 11
    MOV SI, OFFSET msgHitsLbl
    CALL DrawText
    MOV AX, totalHits
    CALL NumToStr
    MOV DH, 4
    MOV DL, 20
    CALL DrawText

    MOV DH, 6
    MOV DL, 10
    MOV BL, 12
    MOV SI, OFFSET msgMissLbl
    CALL DrawText
    MOV AX, totalMisses
    CALL NumToStr
    MOV DH, 6
    MOV DL, 20
    CALL DrawText

    ; accuracy = hits*100/totalAttacks
    MOV AX, totalHits
    MOV BX, 100
    MUL BX
    CMP totalAttacks, 0
    JE DisplayStatsSkipAcc
    MOV BX, totalAttacks
    XOR DX, DX
    DIV BX
    JMP DisplayStatsHaveAcc
DisplayStatsSkipAcc:
    MOV AX, 0
DisplayStatsHaveAcc:
    CALL NumToStr
    MOV DH, 8
    MOV DL, 10
    MOV BL, 13
    PUSH SI
    MOV SI, OFFSET msgAccLbl
    CALL DrawText
    POP SI
    MOV DH, 8
    MOV DL, 22
    CALL DrawText

    MOV DH, 10
    MOV DL, 10
    MOV BL, 14
    MOV SI, OFFSET msgScoreLbl
    CALL DrawText
    MOV AX, score
    CALL NumToStr
    MOV DH, 10
    MOV DL, 20
    CALL DrawText

    MOV DH, 14
    MOV DL, 8
    MOV BL, 15
    MOV SI, OFFSET msgPlayAgain
    CALL DrawText

    POP SI
    POP DX
    POP BX
    POP AX
    RET
DisplayStatistics ENDP

PlayAgainPrompt PROC
PlayAgainWait:
    MOV AH, 00h
    INT 16h
    CMP AL, 'y'
    JE PlayAgainYes
    CMP AL, 'Y'
    JE PlayAgainYes
    CMP AL, 'n'
    JE PlayAgainNo
    CMP AL, 'N'
    JE PlayAgainNo
    JMP PlayAgainWait
PlayAgainYes:
    MOV AL, 'Y'
    RET
PlayAgainNo:
    MOV AL, 'N'
    RET
PlayAgainPrompt ENDP

; ---- SmallDelay: brief pause so messages are readable ----
SmallDelay PROC
    PUSH CX
    PUSH DX
    MOV CX, 0
    MOV DX, 8000
    MOV AH, 86h
    INT 15h
    POP DX
    POP CX
    RET
SmallDelay ENDP

END MAIN