; ============================================================
; BATTLESHIP - 8086 NAVAL STRATEGY GAME
; ============================================================

.MODEL SMALL
.STACK 200h

.DATA
    ; ---------------- messages ----------------
    msgTitle        db 0Dh,0Ah,'================================================',0Dh,0Ah
                    db '   BATTLESHIP - 8086 NAVAL STRATEGY GAME',0Dh,0Ah
                    db '================================================',0Dh,0Ah,'$'
    msgSizePrompt   db 0Dh,0Ah,'Enter battlefield size (5-15): $'
    msgRangeError   db 0Dh,0Ah,'*** Invalid input. Please try again. ***',0Dh,0Ah,'$'
    msgPlaceHeader  db 0Dh,0Ah,'--- Placing ship #$'
    msgLenWord      db ' (length $'
    msgCloseParen   db ') ---',0Dh,0Ah,'$'
    msgRowPrompt    db 'Enter starting ROW (1-$'
    msgColPrompt    db 'Enter starting COLUMN (1-$'
    msgColonSp      db '): $'
    msgOriPrompt    db 'Orientation - H)orizontal or V)ertical: $'
    msgBadCoord     db 0Dh,0Ah,'*** Coordinate out of range. Try again. ***',0Dh,0Ah,'$'
    msgBadOri       db 0Dh,0Ah,'*** Enter H or V only. ***',0Dh,0Ah,'$'
    msgBadFit       db 0Dh,0Ah,'*** Ship does not fit on the battlefield there. Try again. ***',0Dh,0Ah,'$'
    msgBadOverlap   db 0Dh,0Ah,'*** Ship overlaps another ship. Try again. ***',0Dh,0Ah,'$'
    msgYourBoard    db 0Dh,0Ah,'--- YOUR BATTLEFIELD ---',0Dh,0Ah,'$'
    msgPlacedOK     db 0Dh,0Ah,'All fleets deployed successfully.',0Dh,0Ah,'$'
    msgDoneStage1   db 0Dh,0Ah,'Setup complete. Combat is ready.',0Dh,0Ah,'$'
    msgFleetOnce    db 0Dh,0Ah,'--- YOUR FLEET (enter all ships; board is shown once at the end) ---',0Dh,0Ah,'$'
    msgFleetShip    db 'Ship #$'
    msgFleetLen     db '  length=$'
    msgSetupHint    db 0Dh,0Ah,'Enter row, column and orientation for each ship.',0Dh,0Ah
                    db 'If a ship collides or does not fit, only that ship is re-entered.',0Dh,0Ah,'$'
    msgCollision    db 0Dh,0Ah,'*** COLLISION: that ship overlaps another ship. Enter another coordinate. ***',0Dh,0Ah,'$'
    msgCombatTitle  db 'BATTLESHIP - COMBAT',0Dh,0Ah,'$'
    msgEnemyBoard   db 'ENEMY OCEAN - click a cell to fire',0Dh,0Ah,'$'
    msgOwnBoard     db 'YOUR BATTLEFIELD',0Dh,0Ah,'$'
    msgClickFire    db 'Left-click a cell on the enemy board to fire.',0Dh,0Ah,'$'
    msgMouseMissing db 0Dh,0Ah,'Mouse driver not detected. Keyboard coordinate input will be used.',0Dh,0Ah,'$'
    msgAlreadyShot  db '*** You already fired at that cell. Choose another cell. ***',0Dh,0Ah,'$'
    msgYouMiss      db 'Your shot: MISS.',0Dh,0Ah,'$'
    msgYouHit       db 'Your shot: HIT!',0Dh,0Ah,'$'
    msgYouSunk      db 'Your shot: SHIP SUNK!',0Dh,0Ah,'$'
    msgComputerAt   db 'Computer fired at row $'
    msgCommaCol     db ', column $'
    msgComputerMiss db ': MISS.',0Dh,0Ah,'$'
    msgComputerHit  db ': HIT!',0Dh,0Ah,'$'
    msgComputerSunk db ': YOUR SHIP WAS SUNK!',0Dh,0Ah,'$'
    msgContinue     db 'Press any key or left-click to continue...',0Dh,0Ah,'$'
    msgPlayerWin    db '*** YOU WIN - enemy fleet destroyed! ***',0Dh,0Ah,'$'
    msgComputerWin  db '*** COMPUTER WINS - your fleet was destroyed. ***',0Dh,0Ah,'$'
    msgGameOver     db 'Game over. Press any key to exit.',0Dh,0Ah,'$'
    msgKeyboardFire db 'No mouse: enter attack coordinates.',0Dh,0Ah,'$'
    msgAIName       db 'Computer AI: probability-density hunt/target search.',0Dh,0Ah,'$'
    newline         db 0Dh,0Ah,'$'

    ; ---------------- simple mouse UI text ----------------
    msgSetupTitleW   db 'PLACE YOUR FLEET$'
    msgSetupHelpW    db 'Click START cell, then click LEFT / RIGHT / UP / DOWN for direction.$'
    msgFleetLengthsW db 'FLEET LENGTHS$'
    msgSetupShipW    db 'Ship $'
    msgSetupLenW     db '  Length: $'
    msgClickStartW   db 'Click START cell for ship $'
    msgClickDirW     db 'Start selected. Click same ROW or COLUMN for direction.$'
    msgBadDirW       db 'Direction must be left, right, up or down. Try second click again.$'
    msgBadFitW       db 'Ship does not fit in that direction. Choose another start.$'
    msgBadCollideW   db 'Collision with another ship. Choose another start.$'
    msgSetupDoneW    db 'Fleet placed. Starting battle...$'

    msgMyBattleW    db 'MY BATTLEFIELD$'
    msgEnemyBattleW db 'ENEMY BATTLEFIELD$'
    msgOwnLegendW   db 'S ship   X hit   O miss$'
    msgEnemyLegendW db 'Click to fire   X hit   O miss$'
    msgMyHitboxW    db 'MY HITBOX   Hit: $'
    msgMyShotsW     db 'MY SHOTS    Hit: $'
    msgMissW        db '   Miss: $'
    msgScoreW       db 'SCORE       You: $'
    msgEnemyScoreW  db '   Enemy: $'
    msgSlashW       db '/$'
    msgLastW        db 'LAST        You: $'
    msgEnemyLastW   db '   Enemy: $'
    msgDashW        db '-$'
    msgHitShortW    db 'HIT$'
    msgMissShortW   db 'MISS$'
    msgSunkShortW   db 'SUNK$'
    msgFireW        db 'Your turn - click ENEMY BATTLEFIELD.$'
    msgRepeatW      db 'Already fired there. Click another enemy cell.$'
    msgWinW         db 'YOU WIN! Enemy fleet destroyed. Press any key.$'
    msgLoseW        db 'YOU LOST. Enemy fleet revealed. Press any key.$'


    ; ---------------- difficulty menu ----------------
    msgMenuTitle      db 'BATTLESHIP 8086$'
    msgMenuSub        db 'SELECT DIFFICULTY$'
    msgMenuBoxTop     db '+----------------------+$'
    msgMenuEasy       db '|         EASY         |$'
    msgMenuMedium     db '|        MEDIUM        |$'
    msgMenuHard       db '|         HARD         |$'
    msgMenuBoxBottom  db '+----------------------+$'
    msgMenuHint       db 'Click a box to start$'
    msgMenuKeyHint    db 'No mouse: press 1, 2 or 3$'

    ; ---------------- DOS input buffer ----------------
    inBuf           db 8            ; max characters DOS may read
                    db ?             ; DOS fills in actual length here
                    db 8 dup(0)      ; typed characters land here

    ; ---------------- game configuration ----------------
    gridSize    db 10          ; battlefield size, 5-15
    shipCount   db 5           ; ships in play this game
    gridCells   dw 100         ; gridSize * gridSize
    rngSeed     dw 12345
    difficulty  db 3           ; 1=easy, 2=medium, 3=hard

    ; fleet size table, indexed by (gridSize-5)
    fleetCount  db 2,3,3,4,4,5,5,5,6,6,6

    ; fleet length table, one 6-byte row per grid size (0-padded)
    fleetLens   db 3,2,0,0,0,0
                db 3,2,2,0,0,0
                db 4,3,2,0,0,0
                db 4,3,2,2,0,0
                db 5,3,2,2,0,0
                db 5,4,3,3,2,0
                db 5,4,3,3,2,0
                db 5,4,3,3,2,0
                db 5,4,3,3,2,2
                db 5,4,4,3,2,2
                db 5,4,4,3,3,2

    ; ---------------- battlefield arrays (max 15x15) ----------------
    pShipGrid   db 225 dup(0)
    pAtkGrid    db 225 dup(0)
    cShipGrid   db 225 dup(0)
    cAtkGrid    db 225 dup(0)

    ; ---------------- ship records, up to 6 ships per fleet ----------------
    pShipLen    db 6 dup(0)
    pShipRow    db 6 dup(0)
    pShipCol    db 6 dup(0)
    pShipOri    db 6 dup(0)     ; 0 = horizontal, 1 = vertical
    pShipHits   db 6 dup(0)
    pShipDest   db 6 dup(0)

    cShipLen    db 6 dup(0)
    cShipRow    db 6 dup(0)
    cShipCol    db 6 dup(0)
    cShipOri    db 6 dup(0)
    cShipHits   db 6 dup(0)
    cShipDest   db 6 dup(0)

    ; ---------------- working variables ----------------
    curRow      db 0
    curCol      db 0
    curShipK    db 0
    tmpRow      db 0
    tmpCol      db 0
    tmpLen      db 0
    tmpOri      db 0
    tmpValid    db 0
    tmpFailCode db 0     ; 1=out of range, 2=doesn't fit, 3=overlap
    parseError  db 0
    rangeMin    dw 0
    rangeMax    dw 0
    promptPtr   dw 0

    ; parameters for PlaceShip / the two placement routines
    placeShipIdx  db 0
    placeGridOff  dw 0
    placeLenArr   dw 0
    placeRowArr   dw 0
    placeColArr   dw 0
    placeOriArr   dw 0
    placeHitsArr  dw 0
    placeDestArr  dw 0

    ; parameters for DrawBoard
    boardShipPtr  dw 0
    boardAtkPtr   dw 0
    boardMode     db 0     ; 0 = reveal ships, 1 = hide ships (fog of war)
    boardBuf      db 900 dup(0) ; complete rendered board, printed in one DOS call

    ; ---------------- combat / mouse ----------------
    mousePresent  db 0
    mouseShown    db 0
    lastShotResult db 0    ; 1=miss, 2=hit, 3=sunk
    lastShotRow   db 0
    lastShotCol   db 0
    lastShipId    db 0     ; zero-based ship slot

    ; ---------------- fast AI state ----------------
    aiResolvedGrid db 225 dup(0) ; hit cells belonging to already sunk player ships

    ; ---------------- wide mouse UI / combat screen ----------------
    combatDataTop    db 4
    setupBoardLeft   db 4
    ownBoardLeft     db 4
    enemyBoardLeft   db 42
    clickBoardLeft   db 0

    wideShipPtr      dw 0
    wideAtkPtr       dw 0
    wideRowBase      dw 0
    wideMode         db 0       ; 0=reveal fleet, 1=hide ships
    wideLeft         db 0
    videoChar        db 0

    firstClickRow    db 0
    firstClickCol    db 0
    secondClickRow   db 0
    secondClickCol   db 0

    playerHitCount   db 0
    playerMissCount  db 0
    enemyHitCount    db 0
    enemyMissCount   db 0
    playerSunkCount  db 0
    enemySunkCount   db 0
    lastPlayerResult db 0
    lastComputerResult db 0
    ; Separate displayed last-move coordinates. Internally rows remain 0-14,
    ; but the UI prints them as A-O and columns as 1-15.
    lastPlayerRow    db 0
    lastPlayerCol    db 0
    lastComputerRow  db 0
    lastComputerCol  db 0

    aiBaseRow        db 0
    aiBaseCol        db 0
    aiLineStart      db 0           ; MEDIUM/HARD AI: first hit coordinate in locked line
    aiLineEnd        db 0           ; MEDIUM/HARD AI: last hit coordinate in locked line

.CODE

; ============================================================
; MAIN
; ============================================================
main PROC
    MOV AX, @data
    MOV DS, AX

    CALL SeedRandom
    CALL InitMouse
    CALL ShowDifficultyMenu

    ; Normal game setup begins after difficulty is selected.
    CALL ClearScreen
    CALL ShowWelcome
    CALL GetGridSize
    CALL SetupFleet
    CALL ClearBoards

    CALL PlacePlayerFleet
    CALL PlaceComputerFleet
    CALL ShowFinalSetup
    CALL CombatLoop

    MOV AH, 4Ch
    INT 21h
main ENDP

; ============================================================
; DIFFICULTY MENU
; ============================================================
ShowDifficultyMenu PROC
    PUSH AX
    PUSH DX

    CALL HideMouse
    CALL ClearScreen

    ; BATTLESHIP 8086 = 15 characters, centered at column 32.
    MOV DH, 3
    MOV DL, 32
    CALL SetCursor
    MOV DX, OFFSET msgMenuTitle
    CALL PrintString

    MOV DH, 5
    MOV DL, 31
    CALL SetCursor
    MOV DX, OFFSET msgMenuSub
    CALL PrintString

    ; EASY box
    MOV DH, 8
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuBoxTop
    CALL PrintString
    MOV DH, 9
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuEasy
    CALL PrintString
    MOV DH, 10
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuBoxBottom
    CALL PrintString

    ; MEDIUM box
    MOV DH, 12
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuBoxTop
    CALL PrintString
    MOV DH, 13
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuMedium
    CALL PrintString
    MOV DH, 14
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuBoxBottom
    CALL PrintString

    ; HARD box
    MOV DH, 16
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuBoxTop
    CALL PrintString
    MOV DH, 17
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuHard
    CALL PrintString
    MOV DH, 18
    MOV DL, 28
    CALL SetCursor
    MOV DX, OFFSET msgMenuBoxBottom
    CALL PrintString

    MOV DH, 21
    MOV DL, 29
    CALL SetCursor
    CMP mousePresent, 1
    JNE SDM_KeyHint
    MOV DX, OFFSET msgMenuHint
    CALL PrintString
    CALL ShowMouse
    CALL WaitDifficultyMouse
    JMP SDM_Selected

SDM_KeyHint:
    MOV DX, OFFSET msgMenuKeyHint
    CALL PrintString
SDM_KeyWait:
    MOV AH, 00h
    INT 16h
    CMP AL, '1'
    JE SDM_KeyEasy
    CMP AL, '2'
    JE SDM_KeyMedium
    CMP AL, '3'
    JE SDM_KeyHard
    JMP SDM_KeyWait
SDM_KeyEasy:
    MOV difficulty, 1
    JMP SDM_Selected
SDM_KeyMedium:
    MOV difficulty, 2
    JMP SDM_Selected
SDM_KeyHard:
    MOV difficulty, 3

SDM_Selected:
    CALL HideMouse
    POP DX
    POP AX
    RET
ShowDifficultyMenu ENDP

; ------------------------------------------------------------
; WaitDifficultyMouse
; ------------------------------------------------------------
WaitDifficultyMouse PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

WDM_Release:
    MOV AX, 3
    INT 33h
    TEST BX, 1
    JNZ WDM_Release

WDM_Wait:
    MOV AX, 3
    INT 33h
    TEST BX, 1
    JZ WDM_Wait

    ; X pixel -> text column.
    MOV AX, CX
    SHR AX, 1
    SHR AX, 1
    SHR AX, 1
    CMP AL, 28
    JB WDM_Bad
    CMP AL, 51
    JA WDM_Bad

    ; Y pixel -> text row.
    MOV AX, DX
    SHR AX, 1
    SHR AX, 1
    SHR AX, 1

    CMP AL, 8
    JB WDM_Bad
    CMP AL, 10
    JBE WDM_Easy
    CMP AL, 12
    JB WDM_Bad
    CMP AL, 14
    JBE WDM_Medium
    CMP AL, 16
    JB WDM_Bad
    CMP AL, 18
    JBE WDM_Hard
    JMP WDM_Bad

WDM_Easy:
    MOV difficulty, 1
    JMP WDM_Done
WDM_Medium:
    MOV difficulty, 2
    JMP WDM_Done
WDM_Hard:
    MOV difficulty, 3
    JMP WDM_Done

WDM_Bad:
    ; Require a fresh click after an invalid click.
WDM_BadRelease:
    MOV AX, 3
    INT 33h
    TEST BX, 1
    JNZ WDM_BadRelease
    JMP WDM_Wait

WDM_Done:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
WaitDifficultyMouse ENDP

; ============================================================
; ShowWelcome 
; ============================================================
ShowWelcome PROC
    PUSH DX
    MOV DX, OFFSET msgTitle
    CALL PrintString
    POP DX
    RET
ShowWelcome ENDP

; ============================================================
; GetGridSize 
; ============================================================
GetGridSize PROC
    PUSH AX
    PUSH DX

    MOV rangeMin, 5
    MOV rangeMax, 15
    MOV DX, OFFSET msgSizePrompt
    CALL ReadIntRange
    MOV gridSize, AL

    POP DX
    POP AX
    RET
GetGridSize ENDP

; ============================================================
; SetupFleet
; ============================================================
SetupFleet PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI

    MOV AL, gridSize
    SUB AL, 5
    MOV AH, 0
    MOV DI, AX                  ; DI = fleet table row index (0-10)

    MOV SI, OFFSET fleetCount
    ADD SI, DI
    MOV AL, [SI]
    MOV shipCount, AL

    ; Cache gridSize * gridSize for combat/AI scans.
    MOV AL, gridSize
    XOR AH, AH
    MOV BL, gridSize
    XOR BH, BH
    MUL BX
    MOV gridCells, AX

    MOV AX, DI
    MOV BX, 6
    MUL BX                       ; AX = row index * 6 (row width)
    MOV SI, OFFSET fleetLens
    ADD SI, AX                    ; SI -> start of this size's lengths

    MOV CL, shipCount
    XOR CH, CH
    XOR BX, BX                    ; BX = ship slot counter, 0-based

SF_Loop:
    MOV AL, [SI]
    MOV DI, OFFSET pShipLen
    ADD DI, BX
    MOV [DI], AL
    MOV DI, OFFSET cShipLen
    ADD DI, BX
    MOV [DI], AL
    INC SI
    INC BX
    LOOP SF_Loop

    POP DI
    POP SI
    POP CX
    POP BX
    POP AX
    RET
SetupFleet ENDP

; ============================================================
; ClearBoards
; ============================================================
ClearBoards PROC
    PUSH AX
    PUSH CX
    PUSH DI
    PUSH ES

    MOV AX, DS
    MOV ES, AX
    XOR AX, AX
    MOV DI, OFFSET pShipGrid
    MOV CX, 450                  ; 900 bytes / 2
    CLD
    REP STOSW

    ; Clear AI resolved-hit map too (225 bytes).
    XOR AL, AL
    MOV DI, OFFSET aiResolvedGrid
    MOV CX, 225
    REP STOSB

    MOV playerHitCount, 0
    MOV playerMissCount, 0
    MOV enemyHitCount, 0
    MOV enemyMissCount, 0
    MOV playerSunkCount, 0
    MOV enemySunkCount, 0
    MOV lastPlayerResult, 0
    MOV lastComputerResult, 0
    MOV lastPlayerRow, 0
    MOV lastPlayerCol, 0
    MOV lastComputerRow, 0
    MOV lastComputerCol, 0

    POP ES
    POP DI
    POP CX
    POP AX
    RET
ClearBoards ENDP

; ============================================================
; PlacePlayerFleet
; ============================================================
PlacePlayerFleet PROC
    PUSH AX
    PUSH CX

    CMP mousePresent, 1
    JNE PPF_Keyboard

    CALL DrawSetupScreen
    MOV curShipK, 0
PPF_MouseLoop:
    MOV AL, curShipK
    CMP AL, shipCount
    JAE PPF_Done
    MOV placeShipIdx, AL
    CALL PlacePlayerShipMouse
    INC curShipK
    JMP PPF_MouseLoop

PPF_Keyboard:
    ; Fallback for environments without an INT 33h mouse driver.
    CALL ShowFleetList
    MOV curShipK, 0
    MOV CL, shipCount
    XOR CH, CH
PPF_KeyLoop:
    MOV AL, curShipK
    MOV placeShipIdx, AL
    CALL PlacePlayerShip
    INC curShipK
    LOOP PPF_KeyLoop

PPF_Done:
    POP CX
    POP AX
    RET
PlacePlayerFleet ENDP

; ============================================================
; ShowFleetList
; ============================================================
ShowFleetList PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV DX, OFFSET msgFleetOnce
    CALL PrintString

    XOR BX, BX
    MOV CL, shipCount
    XOR CH, CH
SFL_Loop:
    MOV DX, OFFSET msgFleetShip
    CALL PrintString
    MOV AX, BX
    INC AX
    CALL PrintNumber

    MOV DX, OFFSET msgFleetLen
    CALL PrintString
    MOV SI, OFFSET pShipLen
    ADD SI, BX
    MOV AL, [SI]
    XOR AH, AH
    CALL PrintNumber
    CALL PrintNewLine

    INC BX
    LOOP SFL_Loop

    MOV DX, OFFSET msgSetupHint
    CALL PrintString

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ShowFleetList ENDP

; ============================================================
; PlacePlayerShip
; ============================================================
PlacePlayerShip PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV placeGridOff, OFFSET pShipGrid
    MOV placeLenArr, OFFSET pShipLen
    MOV placeRowArr, OFFSET pShipRow
    MOV placeColArr, OFFSET pShipCol
    MOV placeOriArr, OFFSET pShipOri
    MOV placeHitsArr, OFFSET pShipHits
    MOV placeDestArr, OFFSET pShipDest

    MOV SI, OFFSET pShipLen
    MOV AL, placeShipIdx
    MOV AH, 0
    ADD SI, AX
    MOV AL, [SI]
    MOV tmpLen, AL

  
    MOV DX, OFFSET msgPlaceHeader
    CALL PrintString
    MOV AL, placeShipIdx
    MOV AH, 0
    INC AX
    CALL PrintNumber
    MOV DX, OFFSET msgLenWord
    CALL PrintString
    MOV AL, tmpLen
    MOV AH, 0
    CALL PrintNumber
    MOV DX, OFFSET msgCloseParen
    CALL PrintString

PPS_AskRow:
    MOV DX, OFFSET msgRowPrompt
    CALL PrintString
    MOV AL, gridSize
    MOV AH, 0
    CALL PrintNumber
    MOV DX, OFFSET msgColonSp
    CALL PrintString
    CALL ReadLine
    CALL ParseNumber
    CMP parseError, 1
    JE PPS_BadRow
    CMP AX, 1
    JL PPS_BadRow
    MOV BL, gridSize
    MOV BH, 0
    CMP AX, BX
    JG PPS_BadRow
    DEC AX
    MOV tmpRow, AL
    JMP PPS_AskCol

PPS_BadRow:
    MOV DX, OFFSET msgBadCoord
    CALL PrintString
    JMP PPS_AskRow

PPS_AskCol:
    MOV DX, OFFSET msgColPrompt
    CALL PrintString
    MOV AL, gridSize
    MOV AH, 0
    CALL PrintNumber
    MOV DX, OFFSET msgColonSp
    CALL PrintString
    CALL ReadLine
    CALL ParseNumber
    CMP parseError, 1
    JE PPS_BadCol
    CMP AX, 1
    JL PPS_BadCol
    MOV BL, gridSize
    MOV BH, 0
    CMP AX, BX
    JG PPS_BadCol
    DEC AX
    MOV tmpCol, AL
    JMP PPS_AskOri

PPS_BadCol:
    MOV DX, OFFSET msgBadCoord
    CALL PrintString
    JMP PPS_AskCol

PPS_AskOri:
    CALL ReadOrientation
    MOV tmpOri, AL

    MOV BX, OFFSET pShipGrid
    CALL ValidatePlacement
    CMP tmpValid, 1
    JE PPS_Valid

    CMP tmpFailCode, 3
    JE PPS_Overlap
    MOV DX, OFFSET msgBadFit
    CALL PrintString
    JMP PPS_AskRow

PPS_Overlap:
    MOV DX, OFFSET msgCollision
    CALL PrintString
    JMP PPS_AskRow

PPS_Valid:
    CALL PlaceShip

    POP DI
    POP SI
    POP DX
    POP BX
    POP AX
    RET
PlacePlayerShip ENDP


; ============================================================
; MOUSE-BASED STAGE 1
; ============================================================

DrawSetupScreen PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL HideMouse
    CALL ClearScreen

    MOV DH, 0
    MOV DL, setupBoardLeft
    CALL SetCursor
    MOV DX, OFFSET msgSetupTitleW
    CALL PrintString

    MOV DH, 1
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgSetupHelpW
    CALL PrintString

    MOV BL, setupBoardLeft
    CALL DrawWideHeaders

    MOV SI, OFFSET pShipGrid
    MOV DI, OFFSET pAtkGrid
    MOV BL, 0
    MOV BH, setupBoardLeft
    CALL DrawWideBoard

    CALL DrawSetupFleetList
    CALL ShowMouse

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawSetupScreen ENDP

DrawSetupFleetList PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV DH, 2
    MOV DL, 45
    CALL SetCursor
    MOV DX, OFFSET msgFleetLengthsW
    CALL PrintString

    XOR BX, BX
    MOV CL, shipCount
    XOR CH, CH
DSFL_Loop:
    MOV DH, 4
    ADD DH, BL
    MOV DL, 45
    CALL SetCursor
    MOV DX, OFFSET msgSetupShipW
    CALL PrintString
    MOV AX, BX
    INC AX
    CALL PrintNumber
    MOV DX, OFFSET msgSetupLenW
    CALL PrintString
    MOV SI, OFFSET pShipLen
    ADD SI, BX
    MOV AL, [SI]
    XOR AH, AH
    CALL PrintNumber
    INC BX
    LOOP DSFL_Loop

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawSetupFleetList ENDP

ShowSetupStartPrompt PROC
    PUSH AX
    PUSH DX
    MOV DH, 20
    CALL ClearTextRow
    MOV DH, 21
    CALL ClearTextRow
    MOV DH, 20
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgClickStartW
    CALL PrintString
    MOV AL, placeShipIdx
    INC AL
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgSetupLenW
    CALL PrintString
    MOV AL, tmpLen
    XOR AH, AH
    CALL PrintNumber
    POP DX
    POP AX
    RET
ShowSetupStartPrompt ENDP

ShowSetupDirectionPrompt PROC
    PUSH DX
    MOV DH, 20
    CALL ClearTextRow
    MOV DH, 20
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgClickDirW
    CALL PrintString
    POP DX
    RET
ShowSetupDirectionPrompt ENDP

ShowSetupWarning PROC
    ; DX = $-terminated warning
    PUSH DX
    MOV DH, 21
    CALL ClearTextRow
    MOV DH, 21
    MOV DL, 0
    CALL SetCursor
    POP DX
    CALL PrintString
    RET
ShowSetupWarning ENDP

MarkSetupShipPlaced PROC
    PUSH AX
    PUSH DX
    MOV DH, 4
    MOV AL, placeShipIdx
    ADD DH, AL
    MOV DL, 43
    MOV AL, 'X'
    CALL PutVideoChar
    POP DX
    POP AX
    RET
MarkSetupShipPlaced ENDP

PlacePlayerShipMouse PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV placeGridOff, OFFSET pShipGrid
    MOV placeLenArr, OFFSET pShipLen
    MOV placeRowArr, OFFSET pShipRow
    MOV placeColArr, OFFSET pShipCol
    MOV placeOriArr, OFFSET pShipOri
    MOV placeHitsArr, OFFSET pShipHits
    MOV placeDestArr, OFFSET pShipDest

    MOV SI, OFFSET pShipLen
    MOV AL, placeShipIdx
    XOR AH, AH
    ADD SI, AX
    MOV AL, [SI]
    MOV tmpLen, AL

PPSM_RetryStart:
    CALL ShowSetupStartPrompt
    MOV AL, setupBoardLeft
    MOV clickBoardLeft, AL
    CALL WaitWideBoardClick
    MOV AL, tmpRow
    MOV firstClickRow, AL
    MOV AL, tmpCol
    MOV firstClickCol, AL

    CALL ShowSetupDirectionPrompt

PPSM_RetryDirection:
    MOV AL, setupBoardLeft
    MOV clickBoardLeft, AL
    CALL WaitWideBoardClick
    MOV AL, tmpRow
    MOV secondClickRow, AL
    MOV AL, tmpCol
    MOV secondClickCol, AL

    ; Horizontal if the second click is in the same row.
    MOV AL, secondClickRow
    CMP AL, firstClickRow
    JNE PPSM_CheckVertical
    MOV AL, secondClickCol
    CMP AL, firstClickCol
    JE PPSM_BadDirection

    MOV tmpOri, 0
    MOV AL, firstClickRow
    MOV tmpRow, AL
    MOV AL, secondClickCol
    CMP AL, firstClickCol
    JA PPSM_Right

    ; Left: convert anchor to the left-most start cell.
    MOV AL, tmpLen
    DEC AL
    MOV AH, AL
    MOV AL, firstClickCol
    CMP AL, AH
    JB PPSM_BadFit
    SUB AL, AH
    MOV tmpCol, AL
    JMP PPSM_Validate

PPSM_Right:
    MOV AL, firstClickCol
    MOV tmpCol, AL
    JMP PPSM_Validate

PPSM_CheckVertical:
    MOV AL, secondClickCol
    CMP AL, firstClickCol
    JNE PPSM_BadDirection
    MOV AL, secondClickRow
    CMP AL, firstClickRow
    JE PPSM_BadDirection

    MOV tmpOri, 1
    MOV AL, firstClickCol
    MOV tmpCol, AL
    MOV AL, secondClickRow
    CMP AL, firstClickRow
    JA PPSM_Down

    ; Up: convert anchor to the top-most start cell.
    MOV AL, tmpLen
    DEC AL
    MOV AH, AL
    MOV AL, firstClickRow
    CMP AL, AH
    JB PPSM_BadFit
    SUB AL, AH
    MOV tmpRow, AL
    JMP PPSM_Validate

PPSM_Down:
    MOV AL, firstClickRow
    MOV tmpRow, AL
    JMP PPSM_Validate

PPSM_BadDirection:
    MOV DX, OFFSET msgBadDirW
    CALL ShowSetupWarning
    JMP PPSM_RetryDirection

PPSM_BadFit:
    MOV DX, OFFSET msgBadFitW
    CALL ShowSetupWarning
    JMP PPSM_RetryStart

PPSM_Validate:
    MOV BX, OFFSET pShipGrid
    CALL ValidatePlacement
    CMP tmpValid, 1
    JE PPSM_Place
    CMP tmpFailCode, 3
    JE PPSM_Collision
    MOV DX, OFFSET msgBadFitW
    CALL ShowSetupWarning
    JMP PPSM_RetryStart

PPSM_Collision:
    MOV DX, OFFSET msgBadCollideW
    CALL ShowSetupWarning
    JMP PPSM_RetryStart

PPSM_Place:
    CALL HideMouse
    CALL PlaceShip
    MOV SI, OFFSET pShipGrid
    MOV DI, OFFSET pAtkGrid
    MOV BL, 0
    MOV BH, setupBoardLeft
    CALL DrawWideBoard
    CALL MarkSetupShipPlaced
    CALL ShowMouse

    POP DI
    POP SI
    POP DX
    POP BX
    POP AX
    RET
PlacePlayerShipMouse ENDP

; ============================================================
; PlaceComputerFleet 
; ============================================================
PlaceComputerFleet PROC
    PUSH AX
    PUSH CX

    MOV curShipK, 0
    MOV CL, shipCount
    XOR CH, CH
PCF_Loop:
    MOV AL, curShipK
    MOV placeShipIdx, AL
    CALL PlaceComputerShip
    INC curShipK
    LOOP PCF_Loop

    POP CX
    POP AX
    RET
PlaceComputerFleet ENDP

; ============================================================
; PlaceComputerShip
; ============================================================
PlaceComputerShip PROC
    PUSH AX
    PUSH BX
    PUSH SI

    MOV placeGridOff, OFFSET cShipGrid
    MOV placeLenArr, OFFSET cShipLen
    MOV placeRowArr, OFFSET cShipRow
    MOV placeColArr, OFFSET cShipCol
    MOV placeOriArr, OFFSET cShipOri
    MOV placeHitsArr, OFFSET cShipHits
    MOV placeDestArr, OFFSET cShipDest

    MOV SI, OFFSET cShipLen
    MOV AL, placeShipIdx
    XOR AH, AH
    ADD SI, AX
    MOV AL, [SI]
    MOV tmpLen, AL

PCS_FastRetry:
    ; Pick orientation first.
    MOV BX, 2
    CALL Random
    MOV tmpOri, AL
    CMP AL, 1
    JE PCS_FastVertical

    ; Horizontal: any row, only columns where the ship can fit.
    MOV BL, gridSize
    XOR BH, BH
    CALL Random
    MOV tmpRow, AL

    MOV AL, gridSize
    SUB AL, tmpLen
    INC AL                       ; number of valid starting columns
    XOR AH, AH
    MOV BX, AX
    CALL Random
    MOV tmpCol, AL
    JMP PCS_FastValidate

PCS_FastVertical:
    ; Vertical: any column, only rows where the ship can fit.
    MOV AL, gridSize
    SUB AL, tmpLen
    INC AL                       ; number of valid starting rows
    XOR AH, AH
    MOV BX, AX
    CALL Random
    MOV tmpRow, AL

    MOV BL, gridSize
    XOR BH, BH
    CALL Random
    MOV tmpCol, AL

PCS_FastValidate:
    MOV BX, OFFSET cShipGrid
    CALL ValidatePlacement
    CMP tmpValid, 1
    JNE PCS_FastRetry            ; now normally overlap-only retry

    CALL PlaceShip

    POP SI
    POP BX
    POP AX
    RET
PlaceComputerShip ENDP

; ============================================================
; ShowFinalSetup
; ============================================================
ShowFinalSetup PROC
    PUSH BX
    PUSH DX
    PUSH SI
    PUSH DI

    CMP mousePresent, 1
    JNE SFS_Keyboard

    CALL HideMouse
    MOV DH, 20
    CALL ClearTextRow
    MOV DH, 21
    CALL ClearTextRow
    JMP SFS_Done

SFS_Keyboard:
    MOV DX, OFFSET msgPlacedOK
    CALL PrintString
    MOV DX, OFFSET msgYourBoard
    CALL PrintString
    MOV SI, OFFSET pShipGrid
    MOV DI, OFFSET pAtkGrid
    MOV BL, 0
    CALL DrawBoard
    MOV DX, OFFSET msgDoneStage1
    CALL PrintString

SFS_Done:
    POP DI
    POP SI
    POP DX
    POP BX
    RET
ShowFinalSetup ENDP

; ============================================================
; WriteLabel2
; ============================================================
WriteLabel2 PROC
    CMP AL, 10
    JAE WL2_TwoDigit
    MOV BYTE PTR [DI], ' '
    ADD AL, '0'
    MOV [DI+1], AL
    RET
WL2_TwoDigit:
    SUB AL, 10
    ADD AL, '0'
    MOV BYTE PTR [DI], '1'
    MOV [DI+1], AL
    RET
WriteLabel2 ENDP

; ============================================================
; DrawBoard
; ============================================================
DrawBoard PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP

    MOV boardShipPtr, SI
    MOV boardAtkPtr, DI
    MOV boardMode, BL

    MOV DI, OFFSET boardBuf

    ; ---- header: 4 spaces, then column labels ----
    MOV BYTE PTR [DI], ' '
    MOV BYTE PTR [DI+1], ' '
    MOV BYTE PTR [DI+2], ' '
    MOV BYTE PTR [DI+3], ' '
    ADD DI, 4

    MOV CL, gridSize
    XOR CH, CH
    MOV DL, 1                    ; displayed column number
DBH_FastLoop:
    MOV BYTE PTR [DI], ' '
    INC DI
    MOV AL, DL
    CALL WriteLabel2
    ADD DI, 2
    INC DL
    LOOP DBH_FastLoop

    MOV BYTE PTR [DI], 0Dh
    MOV BYTE PTR [DI+1], 0Ah
    ADD DI, 2

    ; BX walks ship grid; SI walks attack grid.
    MOV BX, boardShipPtr
    MOV SI, boardAtkPtr

    MOV CL, gridSize
    XOR CH, CH
    MOV DL, 1                    ; displayed row number
DB_FastRowLoop:
    PUSH CX

    ; Row label: A, B, C ... O (for max 15 rows).
    MOV BYTE PTR [DI], ' '
    MOV AL, DL
    DEC AL
    ADD AL, 'A'
    MOV [DI+1], AL
    ADD DI, 2
    MOV BYTE PTR [DI], ' '
    MOV BYTE PTR [DI+1], ' '
    ADD DI, 2

    MOV CL, gridSize
    XOR CH, CH

DB_FastColLoop:
    MOV AL, [SI]                 ; attack state
    CMP AL, 2
    JE DB_FastHit
    CMP AL, 1
    JE DB_FastMiss

    CMP boardMode, 0
    JNE DB_FastWater
    CMP BYTE PTR [BX], 0
    JE DB_FastWater
    MOV AL, 'S'
    JMP DB_FastStore

DB_FastWater:
    MOV AL, '~'
    JMP DB_FastStore

DB_FastHit:
    MOV AL, 'X'
    JMP DB_FastStore

DB_FastMiss:
    MOV AL, 'O'

DB_FastStore:
    MOV [DI], AL
    MOV BYTE PTR [DI+1], ' '
    MOV BYTE PTR [DI+2], ' '
    ADD DI, 3
    INC BX
    INC SI
    LOOP DB_FastColLoop

    MOV BYTE PTR [DI], 0Dh
    MOV BYTE PTR [DI+1], 0Ah
    ADD DI, 2

    INC DL
    POP CX
    LOOP DB_FastRowLoop

    MOV BYTE PTR [DI], '$'
    MOV DX, OFFSET boardBuf
    CALL PrintString

    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawBoard ENDP

; ============================================================
; ValidatePlacement
; ============================================================
ValidatePlacement PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV tmpValid, 0
    MOV tmpFailCode, 1

    ; Basic start-coordinate range check.
    MOV AL, tmpRow
    CMP AL, gridSize
    JAE VP_FastDone
    MOV AL, tmpCol
    CMP AL, gridSize
    JAE VP_FastDone

    ; End-coordinate fit check.
    MOV tmpFailCode, 2
    CMP tmpOri, 1
    JE VP_FastVertBound

    MOV AL, tmpCol
    ADD AL, tmpLen
    DEC AL
    CMP AL, gridSize
    JAE VP_FastDone
    JMP VP_FastStart

VP_FastVertBound:
    MOV AL, tmpRow
    ADD AL, tmpLen
    DEC AL
    CMP AL, gridSize
    JAE VP_FastDone

VP_FastStart:
    ; AX = tmpRow * gridSize + tmpCol (calculated only once)
    MOV AL, tmpRow
    XOR AH, AH
    MOV DL, gridSize
    XOR DH, DH
    MUL DX
    MOV DL, tmpCol
    XOR DH, DH
    ADD AX, DX

    MOV SI, BX
    ADD SI, AX

    ; DX = pointer step: 1 horizontal, gridSize vertical
    MOV DX, 1
    CMP tmpOri, 1
    JNE VP_FastCheckCells
    MOV DL, gridSize
    XOR DH, DH

VP_FastCheckCells:
    MOV tmpFailCode, 3
    MOV CL, tmpLen
    XOR CH, CH

VP_FastCellLoop:
    CMP BYTE PTR [SI], 0
    JNE VP_FastDone
    ADD SI, DX
    LOOP VP_FastCellLoop

    MOV tmpValid, 1
    MOV tmpFailCode, 0

VP_FastDone:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ValidatePlacement ENDP

; ============================================================
; PlaceShip
; ============================================================
PlaceShip PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; AX = tmpRow * gridSize + tmpCol
    MOV AL, tmpRow
    XOR AH, AH
    MOV DL, gridSize
    XOR DH, DH
    MUL DX
    MOV DL, tmpCol
    XOR DH, DH
    ADD AX, DX

    MOV SI, placeGridOff
    ADD SI, AX

    ; DX = step between cells.
    MOV DX, 1
    CMP tmpOri, 1
    JNE PS_FastHaveStep
    MOV DL, gridSize
    XOR DH, DH

PS_FastHaveStep:
    MOV CL, tmpLen
    XOR CH, CH
    MOV AL, placeShipIdx
    INC AL                      ; grid stores 1-based ship id

PS_FastLoop:
    MOV [SI], AL
    ADD SI, DX
    LOOP PS_FastLoop

    ; Store ship record (DI = zero-based ship slot).
    MOV AL, placeShipIdx
    XOR AH, AH
    MOV DI, AX

    MOV SI, placeLenArr
    ADD SI, DI
    MOV AL, tmpLen
    MOV [SI], AL

    MOV SI, placeRowArr
    ADD SI, DI
    MOV AL, tmpRow
    MOV [SI], AL

    MOV SI, placeColArr
    ADD SI, DI
    MOV AL, tmpCol
    MOV [SI], AL

    MOV SI, placeOriArr
    ADD SI, DI
    MOV AL, tmpOri
    MOV [SI], AL

    MOV SI, placeHitsArr
    ADD SI, DI
    MOV BYTE PTR [SI], 0

    MOV SI, placeDestArr
    ADD SI, DI
    MOV BYTE PTR [SI], 0

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PlaceShip ENDP

; ============================================================
; COMPLETE COMBAT STAGE
; ============================================================

; ------------------------------------------------------------
; ClearScreen
; ------------------------------------------------------------
ClearScreen PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AX, 0600h
    MOV BH, 07h
    MOV CX, 0000h
    MOV DX, 184Fh
    INT 10h

    MOV AH, 02h
    MOV BH, 0
    MOV DX, 0000h
    INT 10h

    POP DX
    POP CX
    POP BX
    POP AX
    RET
ClearScreen ENDP

; ------------------------------------------------------------
; SetCursor
; ------------------------------------------------------------
SetCursor PROC
    PUSH AX
    PUSH BX
    MOV AH, 02h
    MOV BH, 0
    INT 10h
    POP BX
    POP AX
    RET
SetCursor ENDP

; ------------------------------------------------------------
; ClearTextRow
; ------------------------------------------------------------
ClearTextRow PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV DL, 0
    CALL SetCursor
    MOV AH, 09h
    MOV AL, ' '
    MOV BH, 0
    MOV BL, 07h
    MOV CX, 80
    INT 10h

    POP DX
    POP CX
    POP BX
    POP AX
    RET
ClearTextRow ENDP

; ------------------------------------------------------------
; ClearRightPanel 
; ------------------------------------------------------------
ClearRightPanel PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV DH, 0
CRP_Row:
    MOV DL, 40
    CALL SetCursor
    MOV AH, 09h
    MOV AL, ' '
    MOV BH, 0
    MOV BL, 07h
    MOV CX, 40
    INT 10h
    INC DH
    CMP DH, 24
    JB CRP_Row

    POP DX
    POP CX
    POP BX
    POP AX
    RET
ClearRightPanel ENDP

; ------------------------------------------------------------
; PutVideoChar
; ------------------------------------------------------------
PutVideoChar PROC
    PUSH AX
    PUSH BX
    PUSH DI
    PUSH ES

    MOV videoChar, AL
    MOV AL, DH
    XOR AH, AH
    MOV BX, 80
    MUL BX
    XOR BX, BX
    MOV BL, DL
    ADD AX, BX
    SHL AX, 1
    MOV DI, AX

    MOV AX, 0B800h
    MOV ES, AX
    MOV AL, videoChar
    MOV ES:[DI], AL
    MOV BYTE PTR ES:[DI+1], 07h

    POP ES
    POP DI
    POP BX
    POP AX
    RET
PutVideoChar ENDP

; ------------------------------------------------------------
; InitMouse 
; ------------------------------------------------------------
InitMouse PROC
    PUSH AX
    PUSH DX

    XOR AX, AX
    INT 33h
    OR AX, AX
    JZ IM_NoMouse

    MOV mousePresent, 1
    MOV mouseShown, 0
    JMP IM_Done

IM_NoMouse:
    MOV mousePresent, 0
    MOV mouseShown, 0
    MOV DX, OFFSET msgMouseMissing
    CALL PrintString

IM_Done:
    POP DX
    POP AX
    RET
InitMouse ENDP

HideMouse PROC
    CMP mousePresent, 1
    JNE HM_Done
    CMP mouseShown, 1
    JNE HM_Done
    PUSH AX
    MOV AX, 2
    INT 33h
    MOV mouseShown, 0
    POP AX
HM_Done:
    RET
HideMouse ENDP

ShowMouse PROC
    CMP mousePresent, 1
    JNE SM_Done
    CMP mouseShown, 1
    JE SM_Done
    PUSH AX
    MOV AX, 1
    INT 33h
    MOV mouseShown, 1
    POP AX
SM_Done:
    RET
ShowMouse ENDP


DrawWideHeaders PROC
  
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH ES

    MOV AX, 0B800h
    MOV ES, AX

    ; Byte offset for text row 2 = 2 rows * 80 cols * 2 bytes = 320.
    MOV DI, 320

    ; First battlefield cell starts at boardLeft + 3.
    XOR AX, AX
    MOV AL, BL
    ADD AX, 3
    SHL AX, 1
    ADD DI, AX

    XOR SI, SI
    MOV CL, gridSize
    XOR CH, CH

DWH_Loop:
    MOV AX, SI
    INC AL                       ; displayed column = SI + 1
    CMP AL, 10
    JAE DWH_TwoDigit

    ; 1..9 : digit followed by one blank cell character.
    ADD AL, '0'
    MOV ES:[DI], AL
    MOV BYTE PTR ES:[DI+1], 07h
    MOV BYTE PTR ES:[DI+2], ' '
    MOV BYTE PTR ES:[DI+3], 07h
    JMP DWH_Next

DWH_TwoDigit:
    ; 10..15 fit exactly in the two-character cell width.
    MOV BYTE PTR ES:[DI], '1'
    MOV BYTE PTR ES:[DI+1], 07h
    MOV AX, SI
    INC AL
    SUB AL, 10
    ADD AL, '0'
    MOV ES:[DI+2], AL
    MOV BYTE PTR ES:[DI+3], 07h

DWH_Next:
    ADD DI, 4                    ; next 2-character logical cell
    INC SI
    LOOP DWH_Loop

    POP ES
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawWideHeaders ENDP

DrawWideBoard PROC
    ; SI = ship grid, DI = attack grid, BL=0 reveal/1 hide, BH=left column
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH BP
    PUSH ES

    MOV wideShipPtr, SI
    MOV wideAtkPtr, DI
    MOV wideMode, BL
    MOV wideLeft, BH
    MOV wideRowBase, 0
    MOV curRow, 0

    MOV AX, 0B800h
    MOV ES, AX

DWB_RowLoop:
    MOV AL, combatDataTop
    ADD AL, curRow
    XOR AH, AH
    MOV BX, 80
    MUL BX
    XOR BX, BX
    MOV BL, wideLeft
    ADD AX, BX
    SHL AX, 1
    MOV DI, AX

  
    MOV BYTE PTR ES:[DI], ' '
    MOV BYTE PTR ES:[DI+1], 07h
    MOV AL, curRow
    ADD AL, 'A'
    MOV ES:[DI+2], AL
    MOV BYTE PTR ES:[DI+3], 07h
    MOV BYTE PTR ES:[DI+4], ' '
    MOV BYTE PTR ES:[DI+5], 07h
    ADD DI, 6

    MOV BX, wideAtkPtr
    ADD BX, wideRowBase
    MOV SI, wideShipPtr
    ADD SI, wideRowBase
    MOV CL, gridSize
    XOR CH, CH
DWB_CellLoop:
    MOV AL, [BX]
    CMP AL, 2
    JE DWB_Hit
    CMP AL, 1
    JE DWB_Miss
    CMP wideMode, 1
    JE DWB_Water
    CMP BYTE PTR [SI], 0
    JE DWB_Water
    MOV AL, 'S'
    JMP DWB_Store
DWB_Water:
    MOV AL, '~'
    JMP DWB_Store
DWB_Hit:
    MOV AL, 'X'
    JMP DWB_Store
DWB_Miss:
    MOV AL, 'O'
DWB_Store:
    MOV ES:[DI], AL
    MOV BYTE PTR ES:[DI+1], 07h
    MOV BYTE PTR ES:[DI+2], ' '
    MOV BYTE PTR ES:[DI+3], 07h
    ADD DI, 4
    INC BX
    INC SI
    LOOP DWB_CellLoop

    MOV AL, gridSize
    XOR AH, AH
    ADD wideRowBase, AX
    INC curRow
    MOV AL, curRow
    CMP AL, gridSize
    JB DWB_RowLoop

    POP ES
    POP BP
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawWideBoard ENDP

UpdateWideCell PROC
    ; SI ship-grid, DI attack-grid, BL mode, BH board-left. Uses tmpRow/tmpCol.
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI
    PUSH DI
    PUSH ES

    MOV wideShipPtr, SI
    MOV wideAtkPtr, DI
    MOV wideMode, BL
    MOV wideLeft, BH

    CALL CellIndex
    MOV BX, wideAtkPtr
    ADD BX, AX
    MOV AL, [BX]
    CMP AL, 2
    JE UWC_Hit
    CMP AL, 1
    JE UWC_Miss
    CMP wideMode, 1
    JE UWC_Water
    MOV SI, wideShipPtr
    ADD SI, AX
    CMP BYTE PTR [SI], 0
    JE UWC_Water
    MOV AL, 'S'
    JMP UWC_Have
UWC_Water:
    MOV AL, '~'
    JMP UWC_Have
UWC_Hit:
    MOV AL, 'X'
    JMP UWC_Have
UWC_Miss:
    MOV AL, 'O'
UWC_Have:
    MOV videoChar, AL

    MOV AL, combatDataTop
    ADD AL, tmpRow
    XOR AH, AH
    MOV BX, 80
    MUL BX
    XOR BX, BX
    MOV BL, wideLeft
    ADD BL, 3
    MOV DL, tmpCol
    SHL DL, 1
    ADD BL, DL
    ADD AX, BX
    SHL AX, 1
    MOV DI, AX

    MOV AX, 0B800h
    MOV ES, AX
    MOV AL, videoChar
    MOV ES:[DI], AL
    MOV BYTE PTR ES:[DI+1], 07h

    POP ES
    POP DI
    POP SI
    POP DX
    POP BX
    POP AX
    RET
UpdateWideCell ENDP

WaitWideBoardClick PROC
    ; clickBoardLeft selects the board. Returns tmpRow/tmpCol.
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

WWBC_ReleaseFirst:
    MOV AX, 3
    INT 33h
    TEST BX, 1
    JNZ WWBC_ReleaseFirst
WWBC_WaitPress:
    MOV AX, 3
    INT 33h
    TEST BX, 1
    JZ WWBC_WaitPress

    ; pixel Y -> text row
    MOV AX, DX
    SHR AX, 1
    SHR AX, 1
    SHR AX, 1
    MOV BL, combatDataTop
    CMP AL, BL
    JB WWBC_Bad
    SUB AL, BL
    CMP AL, gridSize
    JAE WWBC_Bad
    MOV tmpRow, AL

    ; pixel X -> text column, then divide two-character cell width by 2.
    MOV AX, CX
    SHR AX, 1
    SHR AX, 1
    SHR AX, 1
    MOV BL, clickBoardLeft
    ADD BL, 3
    CMP AL, BL
    JB WWBC_Bad
    SUB AL, BL
    MOV BL, gridSize
    SHL BL, 1
    CMP AL, BL
    JAE WWBC_Bad
    SHR AL, 1
    MOV tmpCol, AL
    JMP WWBC_Done

WWBC_Bad:
WWBC_BadRelease:
    MOV AX, 3
    INT 33h
    TEST BX, 1
    JNZ WWBC_BadRelease
    JMP WWBC_WaitPress

WWBC_Done:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
WaitWideBoardClick ENDP

DrawCombatScreen PROC
    PUSH BX
    PUSH DX
    PUSH SI
    PUSH DI

    CALL HideMouse

    CALL ClearRightPanel
    MOV DH, 0
    CALL ClearTextRow
    MOV DH, 1
    CALL ClearTextRow
    MOV DH, 19
    CALL ClearTextRow
    MOV DH, 20
    CALL ClearTextRow
    MOV DH, 21
    CALL ClearTextRow
    MOV DH, 22
    CALL ClearTextRow
    MOV DH, 23
    CALL ClearTextRow

    MOV DH, 0
    MOV DL, ownBoardLeft
    CALL SetCursor
    MOV DX, OFFSET msgMyBattleW
    CALL PrintString
    MOV DH, 1
    MOV DL, ownBoardLeft
    CALL SetCursor
    MOV DX, OFFSET msgOwnLegendW
    CALL PrintString

    MOV DH, 0
    MOV DL, enemyBoardLeft
    CALL SetCursor
    MOV DX, OFFSET msgEnemyBattleW
    CALL PrintString
    MOV DH, 1
    MOV DL, enemyBoardLeft
    CALL SetCursor
    MOV DX, OFFSET msgEnemyLegendW
    CALL PrintString

    MOV BL, ownBoardLeft
    CALL DrawWideHeaders
    MOV BL, enemyBoardLeft
    CALL DrawWideHeaders

    MOV SI, OFFSET pShipGrid
    MOV DI, OFFSET pAtkGrid
    MOV BL, 0
    MOV BH, ownBoardLeft
    CALL DrawWideBoard

    MOV SI, OFFSET cShipGrid
    MOV DI, OFFSET cAtkGrid
    MOV BL, 1
    MOV BH, enemyBoardLeft
    CALL DrawWideBoard

    CALL ShowSimpleStats

    POP DI
    POP SI
    POP DX
    POP BX
    RET
DrawCombatScreen ENDP

; ------------------------------------------------------------
; WaitBoardClick 
; ------------------------------------------------------------
WaitBoardClick PROC
    PUSH AX
    MOV AL, enemyBoardLeft
    MOV clickBoardLeft, AL
    CALL WaitWideBoardClick
    POP AX
    RET
WaitBoardClick ENDP

; ------------------------------------------------------------
; ReadAttackKeyboard
; ------------------------------------------------------------
ReadAttackKeyboard PROC
    PUSH AX
    PUSH BX
    PUSH DX

RAK_Row:
    MOV DH, 22
    CALL ClearTextRow
    MOV DH, 22
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgKeyboardFire
    CALL PrintString

    MOV DX, OFFSET msgRowPrompt
    CALL PrintString
    MOV AL, gridSize
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgColonSp
    CALL PrintString
    CALL ReadLine
    CALL ParseNumber
    CMP parseError, 1
    JE RAK_Row
    CMP AX, 1
    JL RAK_Row
    MOV BL, gridSize
    XOR BH, BH
    CMP AX, BX
    JG RAK_Row
    DEC AX
    MOV tmpRow, AL

RAK_Col:
    MOV DX, OFFSET msgColPrompt
    CALL PrintString
    MOV AL, gridSize
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgColonSp
    CALL PrintString
    CALL ReadLine
    CALL ParseNumber
    CMP parseError, 1
    JE RAK_Col
    CMP AX, 1
    JL RAK_Col
    MOV BL, gridSize
    XOR BH, BH
    CMP AX, BX
    JG RAK_Col
    DEC AX
    MOV tmpCol, AL

    POP DX
    POP BX
    POP AX
    RET
ReadAttackKeyboard ENDP

; ------------------------------------------------------------
; CellIndex 
; ------------------------------------------------------------
CellIndex PROC
    PUSH BX
    PUSH DX
    MOV AL, tmpRow
    XOR AH, AH
    MOV BL, gridSize
    XOR BH, BH
    MUL BX
    MOV DL, tmpCol
    XOR DH, DH
    ADD AX, DX
    POP DX
    POP BX
    RET
CellIndex ENDP

; ------------------------------------------------------------
; ResolvePlayerShot
; ------------------------------------------------------------
ResolvePlayerShot PROC
    PUSH AX
    PUSH BX
    PUSH SI

    MOV AL, tmpRow
    MOV lastShotRow, AL
    MOV lastPlayerRow, AL
    MOV AL, tmpCol
    MOV lastShotCol, AL
    MOV lastPlayerCol, AL

    CALL CellIndex
    MOV SI, OFFSET cAtkGrid
    ADD SI, AX
    MOV BX, OFFSET cShipGrid
    ADD BX, AX
    CMP BYTE PTR [BX], 0
    JNE RPS_Hit

    MOV BYTE PTR [SI], 1
    MOV lastShotResult, 1
    INC playerMissCount
    JMP RPS_Done

RPS_Hit:
    MOV BYTE PTR [SI], 2
    INC playerHitCount
    MOV AL, [BX]
    DEC AL
    MOV lastShipId, AL
    XOR AH, AH
    MOV BX, AX

    MOV SI, OFFSET cShipHits
    ADD SI, BX
    INC BYTE PTR [SI]

    MOV AL, [SI]
    MOV SI, OFFSET cShipLen
    ADD SI, BX
    CMP AL, [SI]
    JNE RPS_NormalHit

    MOV SI, OFFSET cShipDest
    ADD SI, BX
    MOV BYTE PTR [SI], 1
    MOV lastShotResult, 3
    INC playerSunkCount
    JMP RPS_Done

RPS_NormalHit:
    MOV lastShotResult, 2

RPS_Done:
    POP SI
    POP BX
    POP AX
    RET
ResolvePlayerShot ENDP

; ------------------------------------------------------------
; ResolveComputerShot 
; ------------------------------------------------------------
ResolveComputerShot PROC
    PUSH AX
    PUSH BX
    PUSH SI

    MOV AL, tmpRow
    MOV lastShotRow, AL
    MOV lastComputerRow, AL
    MOV AL, tmpCol
    MOV lastShotCol, AL
    MOV lastComputerCol, AL

    CALL CellIndex
    MOV SI, OFFSET pAtkGrid
    ADD SI, AX
    MOV BX, OFFSET pShipGrid
    ADD BX, AX
    CMP BYTE PTR [BX], 0
    JNE RCS_Hit

    MOV BYTE PTR [SI], 1
    MOV lastShotResult, 1
    INC enemyMissCount
    JMP RCS_Done

RCS_Hit:
    MOV BYTE PTR [SI], 2
    INC enemyHitCount
    MOV AL, [BX]
    DEC AL
    MOV lastShipId, AL
    XOR AH, AH
    MOV BX, AX

    MOV SI, OFFSET pShipHits
    ADD SI, BX
    INC BYTE PTR [SI]

    MOV AL, [SI]
    MOV SI, OFFSET pShipLen
    ADD SI, BX
    CMP AL, [SI]
    JNE RCS_NormalHit

    MOV SI, OFFSET pShipDest
    ADD SI, BX
    MOV BYTE PTR [SI], 1
    MOV lastShotResult, 3
    INC enemySunkCount
    CALL MarkResolvedPlayerShip
    JMP RCS_Done

RCS_NormalHit:
    MOV lastShotResult, 2

RCS_Done:
    POP SI
    POP BX
    POP AX
    RET
ResolveComputerShot ENDP

; ------------------------------------------------------------
; MarkResolvedPlayerShip
; ------------------------------------------------------------
MarkResolvedPlayerShip PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV AL, lastShipId
    XOR AH, AH
    MOV DI, AX

    MOV SI, OFFSET pShipRow
    ADD SI, DI
    MOV AL, [SI]
    MOV tmpRow, AL

    MOV SI, OFFSET pShipCol
    ADD SI, DI
    MOV AL, [SI]
    MOV tmpCol, AL

    MOV SI, OFFSET pShipLen
    ADD SI, DI
    MOV AL, [SI]
    MOV tmpLen, AL

    MOV SI, OFFSET pShipOri
    ADD SI, DI
    MOV AL, [SI]
    MOV tmpOri, AL

    CALL CellIndex
    MOV SI, OFFSET aiResolvedGrid
    ADD SI, AX

    MOV DX, 1
    CMP tmpOri, 1
    JNE MRPS_HaveStep
    MOV DL, gridSize
    XOR DH, DH
MRPS_HaveStep:
    MOV CL, tmpLen
    XOR CH, CH
MRPS_Loop:
    MOV BYTE PTR [SI], 1
    ADD SI, DX
    LOOP MRPS_Loop

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
MarkResolvedPlayerShip ENDP

; ------------------------------------------------------------
; Check fleets destroyed 
; ------------------------------------------------------------
CheckComputerFleetDestroyed PROC
    PUSH CX
    PUSH SI
    MOV SI, OFFSET cShipDest
    MOV CL, shipCount
    XOR CH, CH
CCFD_Loop:
    CMP BYTE PTR [SI], 1
    JNE CCFD_No
    INC SI
    LOOP CCFD_Loop
    MOV AL, 1
    JMP CCFD_Done
CCFD_No:
    XOR AL, AL
CCFD_Done:
    POP SI
    POP CX
    RET
CheckComputerFleetDestroyed ENDP

CheckPlayerFleetDestroyed PROC
    PUSH CX
    PUSH SI
    MOV SI, OFFSET pShipDest
    MOV CL, shipCount
    XOR CH, CH
CPFD_Loop:
    CMP BYTE PTR [SI], 1
    JNE CPFD_No
    INC SI
    LOOP CPFD_Loop
    MOV AL, 1
    JMP CPFD_Done
CPFD_No:
    XOR AL, AL
CPFD_Done:
    POP SI
    POP CX
    RET
CheckPlayerFleetDestroyed ENDP

; ============================================================
; FAST HUNT
; ============================================================

; ------------------------------------------------------------
; IsTmpCellUnattacked
; ------------------------------------------------------------
IsTmpCellUnattacked PROC
    PUSH BX
    PUSH SI
    CALL CellIndex
    MOV SI, OFFSET pAtkGrid
    ADD SI, AX
    CMP BYTE PTR [SI], 0
    JNE ITCU_No
    MOV AL, 1
    JMP ITCU_Done
ITCU_No:
    XOR AL, AL
ITCU_Done:
    POP SI
    POP BX
    RET
IsTmpCellUnattacked ENDP

; ------------------------------------------------------------
; FindTargetShot
; ------------------------------------------------------------
FindTargetShot PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV SI, OFFSET pAtkGrid
    MOV DI, OFFSET aiResolvedGrid
    MOV curRow, 0
    MOV curCol, 0

FTS_Scan:
    CMP BYTE PTR [SI], 2
    JNE FTS_Next
    CMP BYTE PTR [DI], 0
    JNE FTS_Next

    MOV AL, curRow
    MOV aiBaseRow, AL
    MOV AL, curCol
    MOV aiBaseCol, AL

    ; Up
    CMP aiBaseRow, 0
    JE FTS_Right
    MOV AL, aiBaseRow
    DEC AL
    MOV tmpRow, AL
    MOV AL, aiBaseCol
    MOV tmpCol, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FTS_Found

FTS_Right:
    MOV AL, aiBaseCol
    INC AL
    CMP AL, gridSize
    JAE FTS_Down
    MOV tmpCol, AL
    MOV AL, aiBaseRow
    MOV tmpRow, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FTS_Found

FTS_Down:
    MOV AL, aiBaseRow
    INC AL
    CMP AL, gridSize
    JAE FTS_Left
    MOV tmpRow, AL
    MOV AL, aiBaseCol
    MOV tmpCol, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FTS_Found

FTS_Left:
    CMP aiBaseCol, 0
    JE FTS_Next
    MOV AL, aiBaseCol
    DEC AL
    MOV tmpCol, AL
    MOV AL, aiBaseRow
    MOV tmpRow, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FTS_Found

FTS_Next:
    INC SI
    INC DI
    INC curCol
    MOV AL, curCol
    CMP AL, gridSize
    JB FTS_CheckRows
    MOV curCol, 0
    INC curRow
FTS_CheckRows:
    MOV AL, curRow
    CMP AL, gridSize
    JB FTS_Scan

    XOR AL, AL
    JMP FTS_Done

FTS_Found:
    MOV AL, 1

FTS_Done:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
FindTargetShot ENDP

IsTmpCellUnresolvedHit PROC
    PUSH BX
    PUSH SI
    PUSH DI

    CALL CellIndex

    MOV SI, OFFSET pAtkGrid
    ADD SI, AX
    CMP BYTE PTR [SI], 2
    JNE ITUH_No

    MOV DI, OFFSET aiResolvedGrid
    ADD DI, AX
    CMP BYTE PTR [DI], 0
    JNE ITUH_No

    MOV AL, 1
    JMP ITUH_Done

ITUH_No:
    XOR AL, AL

ITUH_Done:
    POP DI
    POP SI
    POP BX
    RET
IsTmpCellUnresolvedHit ENDP

; ------------------------------------------------------------
; FindLockedTargetShot
; ------------------------------------------------------------
FindLockedTargetShot PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    MOV SI, OFFSET pAtkGrid
    MOV DI, OFFSET aiResolvedGrid
    MOV curRow, 0
    MOV curCol, 0

FHTS_Scan:
    ; Current cell must be an unresolved hit.
    CMP BYTE PTR [SI], 2
    JNE FHTS_Next
    CMP BYTE PTR [DI], 0
    JNE FHTS_Next

    MOV AL, curRow
    MOV aiBaseRow, AL
    MOV AL, curCol
    MOV aiBaseCol, AL

    MOV AL, curCol
    INC AL
    CMP AL, gridSize
    JAE FHTS_CheckDownPair

    MOV tmpCol, AL
    MOV AL, curRow
    MOV tmpRow, AL
    CALL IsTmpCellUnresolvedHit
    CMP AL, 1
    JNE FHTS_CheckDownPair

    ; ----- Horizontal direction is now LOCKED. -----
    MOV AL, aiBaseCol
    MOV aiLineStart, AL
    INC AL
    MOV aiLineEnd, AL

FHTS_HScanLeft:
    ; Expand the known continuous X X X run toward the left.
    CMP aiLineStart, 0
    JE FHTS_HScanRight

    MOV AL, aiLineStart
    DEC AL
    MOV tmpCol, AL
    MOV AL, aiBaseRow
    MOV tmpRow, AL
    CALL IsTmpCellUnresolvedHit
    CMP AL, 1
    JNE FHTS_HScanRight

    DEC aiLineStart
    JMP FHTS_HScanLeft

FHTS_HScanRight:
    ; Expand the known continuous run toward the right.
    MOV AL, aiLineEnd
    INC AL
    CMP AL, gridSize
    JAE FHTS_HTryEnds

    MOV tmpCol, AL
    MOV AL, aiBaseRow
    MOV tmpRow, AL
    CALL IsTmpCellUnresolvedHit
    CMP AL, 1
    JNE FHTS_HTryEnds

    INC aiLineEnd
    JMP FHTS_HScanRight

FHTS_HTryEnds:
    ; Prefer the cell immediately after the right edge.
    MOV AL, aiLineEnd
    INC AL
    CMP AL, gridSize
    JAE FHTS_HTryLeftEnd

    MOV tmpCol, AL
    MOV AL, aiBaseRow
    MOV tmpRow, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FHTS_Found

FHTS_HTryLeftEnd:

    CMP aiLineStart, 0
    JE FHTS_Next

    MOV AL, aiLineStart
    DEC AL
    MOV tmpCol, AL
    MOV AL, aiBaseRow
    MOV tmpRow, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FHTS_Found
    JMP FHTS_Next

FHTS_CheckDownPair:

    MOV AL, curRow
    INC AL
    CMP AL, gridSize
    JAE FHTS_Next

    MOV tmpRow, AL
    MOV AL, curCol
    MOV tmpCol, AL
    CALL IsTmpCellUnresolvedHit
    CMP AL, 1
    JNE FHTS_Next

    ; ----- Vertical direction is now LOCKED. -----
    MOV AL, aiBaseRow
    MOV aiLineStart, AL
    INC AL
    MOV aiLineEnd, AL

FHTS_VScanUp:
    ; Expand continuous vertical hits upward.
    CMP aiLineStart, 0
    JE FHTS_VScanDown

    MOV AL, aiLineStart
    DEC AL
    MOV tmpRow, AL
    MOV AL, aiBaseCol
    MOV tmpCol, AL
    CALL IsTmpCellUnresolvedHit
    CMP AL, 1
    JNE FHTS_VScanDown

    DEC aiLineStart
    JMP FHTS_VScanUp

FHTS_VScanDown:
    ; Expand continuous vertical hits downward.
    MOV AL, aiLineEnd
    INC AL
    CMP AL, gridSize
    JAE FHTS_VTryEnds

    MOV tmpRow, AL
    MOV AL, aiBaseCol
    MOV tmpCol, AL
    CALL IsTmpCellUnresolvedHit
    CMP AL, 1
    JNE FHTS_VTryEnds

    INC aiLineEnd
    JMP FHTS_VScanDown

FHTS_VTryEnds:
    ; Prefer continuing below the current vertical hit line.
    MOV AL, aiLineEnd
    INC AL
    CMP AL, gridSize
    JAE FHTS_VTryTopEnd

    MOV tmpRow, AL
    MOV AL, aiBaseCol
    MOV tmpCol, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FHTS_Found

FHTS_VTryTopEnd:

    CMP aiLineStart, 0
    JE FHTS_Next

    MOV AL, aiLineStart
    DEC AL
    MOV tmpRow, AL
    MOV AL, aiBaseCol
    MOV tmpCol, AL
    CALL IsTmpCellUnattacked
    CMP AL, 1
    JE FHTS_Found

FHTS_Next:
    INC SI
    INC DI
    INC curCol
    MOV AL, curCol
    CMP AL, gridSize
    JB FHTS_CheckRows
    MOV curCol, 0
    INC curRow

FHTS_CheckRows:
    MOV AL, curRow
    CMP AL, gridSize
    JB FHTS_Scan

    CALL FindTargetShot
    JMP FHTS_Done

FHTS_Found:
    MOV AL, 1

FHTS_Done:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    RET
FindLockedTargetShot ENDP

; ------------------------------------------------------------
; HuntShot
; ------------------------------------------------------------
HuntShot PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV CX, 24
HS_RandomTry:
    MOV BX, gridCells
    CALL Random                     ; AX = random index
    MOV DX, AX
    MOV SI, OFFSET pAtkGrid
    ADD SI, AX
    CMP BYTE PTR [SI], 0
    JNE HS_RandomNext

    MOV AX, DX
    MOV BL, gridSize
    DIV BL                          ; AL=row, AH=col
    MOV tmpRow, AL
    MOV tmpCol, AH
    ADD AL, AH
    TEST AL, 1
    JZ HS_Done

HS_RandomNext:
    LOOP HS_RandomTry

    ; Deterministic checkerboard scan fallback.
    MOV SI, OFFSET pAtkGrid
    MOV curRow, 0
    MOV curCol, 0
HS_ParityScan:
    CMP BYTE PTR [SI], 0
    JNE HS_ParityNext
    MOV AL, curRow
    ADD AL, curCol
    TEST AL, 1
    JNZ HS_ParityNext
    MOV AL, curRow
    MOV tmpRow, AL
    MOV AL, curCol
    MOV tmpCol, AL
    JMP HS_Done

HS_ParityNext:
    INC SI
    INC curCol
    MOV AL, curCol
    CMP AL, gridSize
    JB HS_ParityCheckRow
    MOV curCol, 0
    INC curRow
HS_ParityCheckRow:
    MOV AL, curRow
    CMP AL, gridSize
    JB HS_ParityScan

    ; Final fallback: first un-attacked cell of any parity.
    MOV SI, OFFSET pAtkGrid
    MOV curRow, 0
    MOV curCol, 0
HS_AnyScan:
    CMP BYTE PTR [SI], 0
    JE HS_AnyFound
    INC SI
    INC curCol
    MOV AL, curCol
    CMP AL, gridSize
    JB HS_AnyCheckRow
    MOV curCol, 0
    INC curRow
HS_AnyCheckRow:
    MOV AL, curRow
    CMP AL, gridSize
    JB HS_AnyScan
    MOV tmpRow, 0
    MOV tmpCol, 0
    JMP HS_Done

HS_AnyFound:
    MOV AL, curRow
    MOV tmpRow, AL
    MOV AL, curCol
    MOV tmpCol, AL

HS_Done:
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
HuntShot ENDP

; ------------------------------------------------------------
; RandomUnattackedShot
; ------------------------------------------------------------
RandomUnattackedShot PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV CX, 32
RAS_RandomTry:
    MOV BX, gridCells
    CALL Random
    MOV DX, AX
    MOV SI, OFFSET pAtkGrid
    ADD SI, AX
    CMP BYTE PTR [SI], 0
    JE RAS_Convert
    LOOP RAS_RandomTry

    ; Fallback: first un-attacked cell.
    MOV SI, OFFSET pAtkGrid
    XOR DX, DX
    MOV CX, gridCells
RAS_Scan:
    CMP BYTE PTR [SI], 0
    JE RAS_Convert
    INC SI
    INC DX
    LOOP RAS_Scan

    ; Safety fallback (normally unreachable before game-over).
    XOR DX, DX

RAS_Convert:
    MOV AX, DX
    MOV BL, gridSize
    DIV BL                          ; AL=row, AH=column
    MOV tmpRow, AL
    MOV tmpCol, AH

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
RandomUnattackedShot ENDP

; ------------------------------------------------------------
; ComputerChooseShot 
; ------------------------------------------------------------
ComputerChooseShot PROC
    CMP difficulty, 1
    JE CCS_Easy
    CMP difficulty, 2
    JE CCS_Medium

CCS_Hard:
 
    CALL FindLockedTargetShot
    CMP AL, 1
    JE CCS_Done

    ; No active hit: use parity/checkerboard hunt.
    CALL HuntShot
    JMP CCS_Done

CCS_Medium:
 
    CALL FindLockedTargetShot
    CMP AL, 1
    JE CCS_Done

    CALL RandomUnattackedShot
    JMP CCS_Done

CCS_Easy:
    ; Easy never uses previous hit information.
    CALL RandomUnattackedShot

CCS_Done:
    RET
ComputerChooseShot ENDP


PrintResultShort PROC
    ; AL = 0 none, 1 miss, 2 hit, 3 sunk
    PUSH DX
    CMP AL, 1
    JE PRS_Miss
    CMP AL, 2
    JE PRS_Hit
    CMP AL, 3
    JE PRS_Sunk
    MOV DX, OFFSET msgDashW
    JMP PRS_Print
PRS_Miss:
    MOV DX, OFFSET msgMissShortW
    JMP PRS_Print
PRS_Hit:
    MOV DX, OFFSET msgHitShortW
    JMP PRS_Print
PRS_Sunk:
    MOV DX, OFFSET msgSunkShortW
PRS_Print:
    CALL PrintString
    POP DX
    RET
PrintResultShort ENDP

PrintMoveCoordinate PROC
    PUSH AX
    PUSH BX
    PUSH DX

    MOV DL, ' '
    CALL PrintChar
    MOV DL, '('
    CALL PrintChar

    ; Row letter.
    ADD AL, 'A'
    MOV DL, AL
    CALL PrintChar

    ; Column number is stored 0-based, display 1-based.
    MOV AL, BL
    XOR AH, AH
    INC AX
    CALL PrintNumber

    MOV DL, ')'
    CALL PrintChar

    POP DX
    POP BX
    POP AX
    RET
PrintMoveCoordinate ENDP

ShowSimpleStats PROC
    PUSH AX
    PUSH DX

    MOV DH, 19
    CALL ClearTextRow
    MOV DH, 19
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgFireW
    CALL PrintString

    MOV DH, 20
    CALL ClearTextRow
    MOV DH, 20
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgMyHitboxW
    CALL PrintString
    MOV AL, enemyHitCount
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgMissW
    CALL PrintString
    MOV AL, enemyMissCount
    XOR AH, AH
    CALL PrintNumber

    MOV DH, 21
    CALL ClearTextRow
    MOV DH, 21
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgMyShotsW
    CALL PrintString
    MOV AL, playerHitCount
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgMissW
    CALL PrintString
    MOV AL, playerMissCount
    XOR AH, AH
    CALL PrintNumber

    MOV DH, 22
    CALL ClearTextRow
    MOV DH, 22
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgScoreW
    CALL PrintString
    MOV AL, playerSunkCount
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgSlashW
    CALL PrintString
    MOV AL, shipCount
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgEnemyScoreW
    CALL PrintString
    MOV AL, enemySunkCount
    XOR AH, AH
    CALL PrintNumber
    MOV DX, OFFSET msgSlashW
    CALL PrintString
    MOV AL, shipCount
    XOR AH, AH
    CALL PrintNumber

    MOV DH, 23
    CALL ClearTextRow
    MOV DH, 23
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgLastW
    CALL PrintString
    MOV AL, lastPlayerResult
    CALL PrintResultShort
    CMP lastPlayerResult, 0
    JE SSS_NoPlayerCoord
    MOV AL, lastPlayerRow
    MOV BL, lastPlayerCol
    CALL PrintMoveCoordinate
SSS_NoPlayerCoord:

    MOV DX, OFFSET msgEnemyLastW
    CALL PrintString
    MOV AL, lastComputerResult
    CALL PrintResultShort
    CMP lastComputerResult, 0
    JE SSS_NoEnemyCoord
    MOV AL, lastComputerRow
    MOV BL, lastComputerCol
    CALL PrintMoveCoordinate
SSS_NoEnemyCoord:

    POP DX
    POP AX
    RET
ShowSimpleStats ENDP

ShowRepeatSimple PROC
    PUSH DX
    MOV DH, 19
    CALL ClearTextRow
    MOV DH, 19
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgRepeatW
    CALL PrintString
    POP DX
    RET
ShowRepeatSimple ENDP

UpdatePlayerShotViews PROC
    PUSH BX
    PUSH SI
    PUSH DI
    MOV SI, OFFSET cShipGrid
    MOV DI, OFFSET cAtkGrid
    MOV BL, 1
    MOV BH, enemyBoardLeft
    CALL UpdateWideCell
    POP DI
    POP SI
    POP BX
    RET
UpdatePlayerShotViews ENDP

UpdateComputerShotViews PROC
    PUSH BX
    PUSH SI
    PUSH DI
    MOV SI, OFFSET pShipGrid
    MOV DI, OFFSET pAtkGrid
    MOV BL, 0
    MOV BH, ownBoardLeft
    CALL UpdateWideCell
    POP DI
    POP SI
    POP BX
    RET
UpdateComputerShotViews ENDP

CombatLoop PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI

    CALL DrawCombatScreen
    CALL ShowMouse

CL_PlayerTurn:
CL_GetPlayerShot:
    CMP mousePresent, 1
    JNE CL_KeyboardShot
    CALL WaitBoardClick
    JMP CL_CheckRepeat

CL_KeyboardShot:
    CALL HideMouse
    CALL ReadAttackKeyboard

CL_CheckRepeat:
    CALL CellIndex
    MOV SI, OFFSET cAtkGrid
    ADD SI, AX
    CMP BYTE PTR [SI], 0
    JE CL_PlayerShotOK
    CALL ShowRepeatSimple
    CALL ShowMouse
    JMP CL_GetPlayerShot

CL_PlayerShotOK:
    CALL HideMouse
    CALL ResolvePlayerShot
    MOV AL, lastShotResult
    MOV lastPlayerResult, AL
    CALL UpdatePlayerShotViews

    CALL CheckComputerFleetDestroyed
    CMP AL, 1
    JE CL_PlayerWins

    CALL ComputerChooseShot
    CALL ResolveComputerShot
    MOV AL, lastShotResult
    MOV lastComputerResult, AL

    MOV AL, lastShotRow
    MOV tmpRow, AL
    MOV AL, lastShotCol
    MOV tmpCol, AL
    CALL UpdateComputerShotViews
    CALL ShowSimpleStats

    CALL CheckPlayerFleetDestroyed
    CMP AL, 1
    JE CL_ComputerWins

    CALL ShowMouse
    JMP CL_PlayerTurn

CL_PlayerWins:
    MOV lastComputerResult, 0
    CALL ShowSimpleStats
    CALL HideMouse
    ; Reveal the real enemy fleet on the SAME enemy battlefield.
    MOV SI, OFFSET cShipGrid
    MOV DI, OFFSET cAtkGrid
    MOV BL, 0
    MOV BH, enemyBoardLeft
    CALL DrawWideBoard
    MOV DH, 19
    CALL ClearTextRow
    MOV DH, 19
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgWinW
    CALL PrintString
    JMP CL_GameOver

CL_ComputerWins:
    CALL HideMouse
    ; On loss, reveal enemy fleet exactly as requested.
    MOV SI, OFFSET cShipGrid
    MOV DI, OFFSET cAtkGrid
    MOV BL, 0
    MOV BH, enemyBoardLeft
    CALL DrawWideBoard
    CALL ShowSimpleStats
    MOV DH, 19
    CALL ClearTextRow
    MOV DH, 19
    MOV DL, 0
    CALL SetCursor
    MOV DX, OFFSET msgLoseW
    CALL PrintString

CL_GameOver:
    MOV AH, 00h
    INT 16h

    POP SI
    POP DX
    POP BX
    POP AX
    RET
CombatLoop ENDP


ReadOrientation PROC
    PUSH DX

RO_Retry:
    MOV DX, OFFSET msgOriPrompt
    CALL PrintString
    MOV AH, 01h
    INT 21h
    CALL PrintNewLine

    CMP AL, 'h'
    JE RO_Horiz
    CMP AL, 'H'
    JE RO_Horiz
    CMP AL, 'v'
    JE RO_Vert
    CMP AL, 'V'
    JE RO_Vert

    MOV DX, OFFSET msgBadOri
    CALL PrintString
    JMP RO_Retry

RO_Horiz:
    MOV AL, 0
    JMP RO_Done
RO_Vert:
    MOV AL, 1
RO_Done:
    POP DX
    RET
ReadOrientation ENDP

ReadIntRange PROC
    PUSH BX
    PUSH DX

    MOV promptPtr, DX

RIR_Retry:
    MOV DX, promptPtr
    CALL PrintString
    CALL ReadLine
    CALL ParseNumber
    CMP parseError, 1
    JE RIR_Bad
    CMP AX, rangeMin
    JL RIR_Bad
    CMP AX, rangeMax
    JG RIR_Bad
    JMP RIR_Ok

RIR_Bad:
    MOV DX, OFFSET msgRangeError
    CALL PrintString
    JMP RIR_Retry

RIR_Ok:
    POP DX
    POP BX
    RET
ReadIntRange ENDP

; ============================================================
; ReadLine
; ============================================================
ReadLine PROC
    PUSH AX
    PUSH DX
    MOV AH, 0Ah
    MOV DX, OFFSET inBuf
    INT 21h
    CALL PrintNewLine
    POP DX
    POP AX
    RET
ReadLine ENDP


ParseNumber PROC
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV parseError, 0
    MOV BX, 0
    MOV SI, OFFSET inBuf
    ADD SI, 2
    MOV CL, inBuf[1]
    XOR CH, CH
    CMP CX, 0
    JNE PNu_Loop
    MOV parseError, 1
    JMP PNu_Done

PNu_Loop:
    MOV AL, [SI]
    CMP AL, '0'
    JB PNu_BadChar
    CMP AL, '9'
    JA PNu_BadChar
    SUB AL, '0'
    MOV AH, 0
    PUSH AX
    MOV AX, BX
    MOV DX, 10
    MUL DX
    MOV BX, AX
    POP AX
    ADD BX, AX
    INC SI
    LOOP PNu_Loop
    JMP PNu_Done

PNu_BadChar:
    MOV parseError, 1

PNu_Done:
    MOV AX, BX
    POP SI
    POP DX
    POP CX
    POP BX
    RET
ParseNumber ENDP

; ============================================================
; Basic I/O helpers
; ============================================================
PrintString PROC
    PUSH AX
    MOV AH, 09h
    INT 21h
    POP AX
    RET
PrintString ENDP

PrintChar PROC
    PUSH AX
    MOV AH, 02h
    INT 21h
    POP AX
    RET
PrintChar ENDP

PrintNewLine PROC
    PUSH DX
    MOV DX, OFFSET newline
    CALL PrintString
    POP DX
    RET
PrintNewLine ENDP

; PrintNumber - prints AX (0-65535) in decimal, no leading zeros
PrintNumber PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV CX, 0
    MOV BX, 10

    CMP AX, 0
    JNE PN_SplitLoop
    MOV DL, '0'
    CALL PrintChar
    JMP PN_Done

PN_SplitLoop:
    CMP AX, 0
    JE PN_PrintLoop
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    JMP PN_SplitLoop

PN_PrintLoop:
    CMP CX, 0
    JE PN_Done
    POP DX
    ADD DL, '0'
    CALL PrintChar
    DEC CX
    JMP PN_PrintLoop

PN_Done:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PrintNumber ENDP

; ============================================================
; Random number generation
; ============================================================
SeedRandom PROC
    PUSH AX
    PUSH CX
    PUSH DX
    MOV AH, 00h
    INT 1Ah                      ; CX:DX = timer ticks since midnight
    MOV AX, DX
    OR AX, AX
    JNZ SR_FastStore
    MOV AX, 0ACE1h               ; LFSR must never have a zero state
SR_FastStore:
    MOV rngSeed, AX
    POP DX
    POP CX
    POP AX
    RET
SeedRandom ENDP

; Random - BX = exclusive upper bound, AX = 0..BX-1
Random PROC
    PUSH DX

    MOV AX, rngSeed
    SHR AX, 1
    JNC RNG_NoXor
    XOR AX, 0B400h               ; 16-bit Galois LFSR feedback mask
RNG_NoXor:
    MOV rngSeed, AX

    ; Scale 0..65535 to 0..BX-1 using the high product word.
    MUL BX                       ; DX:AX = random16 * BX
    MOV AX, DX

    POP DX
    RET
Random ENDP


END main
