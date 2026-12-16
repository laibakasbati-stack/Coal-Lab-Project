;SAAD'S PART START: Program flow, menus and data section

INCLUDE Irvine32.inc

.data
bannerMsg     BYTE 13,10,"========================================================",13,10
              BYTE "        3x3 DETERMINANT & INVERSE CALCULATOR",13,10
              BYTE "========================================================",13,10,0
inputMsg      BYTE 13,10,"Enter the 3x3 integer matrix A (row by row):",13,10,0
promptMsg     BYTE "Enter a",0
colonMsg      BYTE ": ",0
invalidMsg    BYTE "Invalid input. Enter a whole number from -2147483648 to 2147483647.",13,10,0
matrixMsg     BYTE 13,10,"Matrix A:",13,10,0
confirmMsg    BYTE 13,10,"Is this matrix correct? (1 = Yes, 2 = No, re-enter): ",0
confirmErr    BYTE "Invalid choice. Enter 1 or 2.",13,10,0
menuMsg       BYTE 13,10,"MATRIX OPERATIONS: ",13,10
              BYTE "1. Calculate Determinant",13,10
              BYTE "2. Calculate Inverse",13,10
              BYTE "3. Re-enter Matrix",13,10
              BYTE "4. Exit",13,10
              BYTE "Enter choice: ",0
choiceErr     BYTE "Invalid choice. Select 1 to 4.",13,10,0

detStepsMsg   BYTE 13,10,"DETERMINANT CALCULATION STEPS: ",13,10
              BYTE "FORMULA: det(A) = a11*C11 + a12*C12 + a13*C13",13,10
              BYTE "         where Cij = (-1)^(i+j) * (2x2 minor Mij)",13,10,0
cofMsg        BYTE 13,10,"STEP 1: Cofactor matrix C:",13,10,0
expandMsg     BYTE 13,10,"STEP 2: Expand along the first row:",13,10
              BYTE "det(A) = (",0
timesMsg      BYTE " * ",0
closePlusMsg  BYTE ") + (",0
closeMsg      BYTE ")",13,10,0
equalsOpenMsg BYTE "       = (",0
equalsMsg     BYTE "       = ",0
detResultMsg  BYTE 13,10,"RESULT: det(A) = ",0
approxMsg     BYTE "NOTE: the entries are too large for exact results, so the values shown are rounded.",13,10,0

invStepsMsg   BYTE 13,10,"INVERSE CALCULATION STEPS: ",13,10
              BYTE "FORMULA: A^-1 = (1 / det(A)) * adj(A)",13,10,0
adjMsg        BYTE 13,10,"STEP 1: adj(A) = transpose of the cofactor matrix C:",13,10,0
divideMsg     BYTE 13,10,"STEP 2: Divide every element of adj(A) by det(A) = ",0
inverseMsg    BYTE 13,10,"RESULT: Inverse matrix A^-1:",13,10,0
singularMsg   BYTE 13,10,"det(A) = 0, so matrix A is SINGULAR. The inverse does not exist.",13,10,0
exitMsg       BYTE 13,10,"Program ended. Goodbye!",13,10,0

;matrices and results 
A         SDWORD 9 DUP(0)        
Cof       QWORD  9 DUP(0)        
Adj       QWORD  9 DUP(0)        
Det       REAL10 0.0             
DetExact  DWORD  1              
Two63     REAL8  43E0000000000000r   

;work variables 
RemR1     DWORD ?              
RemR2     DWORD ?
RemC1     DWORD ?              
RemC2     DWORD ?
RowIndex  DWORD ?
ColIndex  DWORD ?
Temp64    QWORD ?
inBuffer  BYTE 40 DUP(0)         
digitBuf  BYTE 24 DUP(0)        

.code
main PROC

    finit                        

    mov edx, OFFSET bannerMsg
    call WriteString
    call GetMatrix               

MenuLoop:
    mov edx, OFFSET menuMsg
    call WriteString
    call ReadValidInt           
    jc BadChoice
    cmp eax, 1
    je DoDet
    cmp eax, 2
    je DoInverse
    cmp eax, 3
    je DoReenter
    cmp eax, 4
    je Finish

BadChoice:
    mov edx, OFFSET choiceErr
    call WriteString
    jmp MenuLoop

DoDet:
    call BuildCofactors
    call ShowDetSteps
    jmp MenuLoop

DoInverse:
    call BuildCofactors
    call ShowDetSteps

    fld Det
    ftst                        
    fnstsw ax
    fstp st(0)
    sahf
    je Singular

    call BuildAdjugate
    call ShowInverseSteps
    jmp MenuLoop

Singular:
    mov edx, OFFSET singularMsg
    call WriteString
    jmp MenuLoop

DoReenter:
    call GetMatrix
    jmp MenuLoop

Finish:
    mov edx, OFFSET exitMsg
    call WriteString
    exit
main ENDP

GetMatrix PROC
GM_Read:
    call ReadMatrix
    call ShowMatrix
GM_Ask:
    mov edx, OFFSET confirmMsg
    call WriteString
    call ReadValidInt
    jc GM_Bad
    cmp eax, 1
    je GM_Done
    cmp eax, 2
    je GM_Read
GM_Bad:
    mov edx, OFFSET confirmErr
    call WriteString
    jmp GM_Ask
GM_Done:
    ret
GetMatrix ENDP


; SAAD'S PART ENDS


; WARISHA'S PART: Input and validation


ReadValidInt PROC
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov edx, OFFSET inBuffer
    mov ecx, SIZEOF inBuffer
    call ReadString
    mov esi, OFFSET inBuffer
    mov edi, 0                  
    mov ebx, 0                  
    mov ecx, 0                   

RV_SkipLead:                   
    mov al, [esi]
    cmp al, ' '
    je RV_LeadNext
    cmp al, 9
    jne RV_Sign
RV_LeadNext:
    inc esi
    jmp RV_SkipLead

RV_Sign:                         
    cmp al, '+'
    je RV_SignNext
    cmp al, '-'
    jne RV_Digits
    mov edi, 1
RV_SignNext:
    inc esi

RV_Digits:
    movzx eax, BYTE PTR [esi]
    cmp al, '0'
    jb RV_DigitsDone
    cmp al, '9'
    ja RV_DigitsDone
    sub eax, '0'
    cmp ebx, 214748364           
    ja RV_Bad
    imul ebx, 10
    add ebx, eax
    mov edx, 7FFFFFFFh
    add edx, edi                 
    cmp ebx, edx
    ja RV_Bad
    inc ecx
    inc esi
    jmp RV_Digits

RV_DigitsDone:
    cmp ecx, 0                   
    je RV_Bad
RV_SkipTrail:                   
    mov al, [esi]
    cmp al, ' '
    je RV_TrailNext
    cmp al, 9
    jne RV_CheckEnd
RV_TrailNext:
    inc esi
    jmp RV_SkipTrail
RV_CheckEnd:
    cmp al, 0                    
    jne RV_Bad

    mov eax, ebx
    cmp edi, 0
    je RV_Good
    neg eax
RV_Good:
    clc
    jmp RV_Exit
RV_Bad:
    mov eax, 0
    stc
RV_Exit:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    ret
ReadValidInt ENDP

ReadMatrix PROC
    pushad
    mov edx, OFFSET inputMsg
    call WriteString
    mov RowIndex, 0

RM_Row:
    cmp RowIndex, 3
    jae RM_Done
    mov ColIndex, 0

RM_Col:
    cmp ColIndex, 3
    jae RM_NextRow

RM_Ask:                          
    mov edx, OFFSET promptMsg
    call WriteString
    mov eax, RowIndex
    add eax, '1'
    call WriteChar
    mov eax, ColIndex
    add eax, '1'
    call WriteChar
    mov edx, OFFSET colonMsg
    call WriteString

    call ReadValidInt
    jnc RM_Store
    mov edx, OFFSET invalidMsg
    call WriteString
    jmp RM_Ask                  

RM_Store:                        
    mov ebx, RowIndex
    imul ebx, 3
    add ebx, ColIndex
    mov A[ebx*4], eax
    inc ColIndex
    jmp RM_Col

RM_NextRow:
    inc RowIndex
    jmp RM_Row

RM_Done:
    popad
    ret
ReadMatrix ENDP

ShowMatrix PROC
    pushad
    mov edx, OFFSET matrixMsg
    call WriteString
    mov esi, OFFSET A
    mov ebx, 4                  
    call Print3x3
    popad
    ret
ShowMatrix ENDP


; WARISHA'S PART ENDS


; LAIBA'S PART STARTS: Determinant


Det2x2 PROC
    push eax

    mov eax, RemR1              
    imul eax, 3
    add eax, RemC1
    fild DWORD PTR A[eax*4]
    mov eax, RemR2               
    imul eax, 3
    add eax, RemC2
    fimul DWORD PTR A[eax*4]

    mov eax, RemR1               
    imul eax, 3
    add eax, RemC2
    fild DWORD PTR A[eax*4]
    mov eax, RemR2               
    imul eax, 3
    add eax, RemC1
    fimul DWORD PTR A[eax*4]

    fsubp st(1), st(0)           

    pop eax
    ret
Det2x2 ENDP

CalcCofactor PROC
    pushad

    mov RemR1, 0
    mov RemR2, 2
    cmp esi, 0
    jne CC_R2
    mov RemR1, 1
CC_R2:
    cmp esi, 2
    jne CC_Cols
    mov RemR2, 1

CC_Cols:                        
    mov RemC1, 0
    mov RemC2, 2
    cmp edi, 0
    jne CC_C2
    mov RemC1, 1
CC_C2:
    cmp edi, 2
    jne CC_Minor
    mov RemC2, 1

CC_Minor:
    call Det2x2
    mov eax, esi
    add eax, edi
    test eax, 1                  
    jz CC_Done
    fchs
CC_Done:
    popad
    ret
CalcCofactor ENDP

BuildCofactors PROC
    pushad
    fclex                      

    mov esi, 0
BC_Row:
    mov edi, 0
BC_Col:
    call CalcCofactor            
    mov eax, esi
    imul eax, 3
    add eax, edi
    fistp QWORD PTR Cof[eax*8]   
    inc edi
    cmp edi, 3
    jb BC_Col
    inc esi
    cmp esi, 3
    jb BC_Row

    fild DWORD PTR A[0]          
    fild QWORD PTR Cof[0]
    fmulp st(1), st(0)
    fild DWORD PTR A[4]          
    fild QWORD PTR Cof[8]
    fmulp st(1), st(0)
    faddp st(1), st(0)
    fild DWORD PTR A[8]          
    fild QWORD PTR Cof[16]
    fmulp st(1), st(0)
    faddp st(1), st(0)
    fstp Det

    mov DetExact, 1
    fnstsw ax
    test ax, 20h                 
    jnz BC_NotExact
    fld Det                      
    fabs                        
    fcomp Two63
    fnstsw ax
    sahf
    jb BC_Done
BC_NotExact:
    mov DetExact, 0
BC_Done:
    popad
    ret
BuildCofactors ENDP

ShowDetSteps PROC
    pushad
    mov edx, OFFSET detStepsMsg
    call WriteString
    mov edx, OFFSET cofMsg
    call WriteString
    mov esi, OFFSET Cof
    mov ebx, 8
    call Print3x3

    ; det(A) = (a11 * C11) + (a12 * C12) + (a13 * C13)
    mov edx, OFFSET expandMsg
    call WriteString
    mov ecx, 0
SD_Terms:
    fild DWORD PTR A[ecx*4]
    call PrintNum
    mov edx, OFFSET timesMsg
    call WriteString
    fild QWORD PTR Cof[ecx*8]
    call PrintNum
    inc ecx
    cmp ecx, 3
    je SD_TermsDone
    mov edx, OFFSET closePlusMsg
    call WriteString
    jmp SD_Terms
SD_TermsDone:
    mov edx, OFFSET closeMsg
    call WriteString

    ;        = (product1) + (product2) + (product3)
    mov edx, OFFSET equalsOpenMsg
    call WriteString
    mov ecx, 0
SD_Products:
    fild DWORD PTR A[ecx*4]
    fild QWORD PTR Cof[ecx*8]
    fmulp st(1), st(0)
    call PrintNum
    inc ecx
    cmp ecx, 3
    je SD_ProductsDone
    mov edx, OFFSET closePlusMsg
    call WriteString
    jmp SD_Products
SD_ProductsDone:
    mov edx, OFFSET closeMsg
    call WriteString

    ;        = det
    mov edx, OFFSET equalsMsg
    call WriteString
    fld Det
    call PrintNum
    call Crlf

    mov edx, OFFSET detResultMsg
    call WriteString
    fld Det
    call PrintNum
    call Crlf

    cmp DetExact, 1
    je SD_Done
    mov edx, OFFSET approxMsg
    call WriteString
SD_Done:
    popad
    ret
ShowDetSteps ENDP


; LAIBA'S PART ENDS


; HUSSAIN'S PART STARTS: Inverse and singularity check


BuildAdjugate PROC
    pushad
    mov esi, 0                   
BA_Row:
    mov edi, 0                   
BA_Col:
    mov eax, edi                 
    imul eax, 3
    add eax, esi
    mov ebx, esi                 
    imul ebx, 3
    add ebx, edi
    mov ecx, DWORD PTR Cof[eax*8]
    mov edx, DWORD PTR Cof[eax*8+4]
    mov DWORD PTR Adj[ebx*8], ecx
    mov DWORD PTR Adj[ebx*8+4], edx
    inc edi
    cmp edi, 3
    jb BA_Col
    inc esi
    cmp esi, 3
    jb BA_Row
    popad
    ret
BuildAdjugate ENDP

ShowInverseSteps PROC
    pushad
    mov edx, OFFSET invStepsMsg
    call WriteString
    mov edx, OFFSET adjMsg
    call WriteString
    mov esi, OFFSET Adj
    mov ebx, 8
    call Print3x3

    mov edx, OFFSET divideMsg
    call WriteString
    fld Det
    call PrintNum
    call Crlf

    mov edx, OFFSET inverseMsg
    call WriteString
    mov ecx, 0                 
    mov edi, 0                  
SI_Loop:
    mov al, 9                   
    call WriteChar
    fild QWORD PTR Adj[ecx*8]
    call PrintFraction           
    inc edi
    cmp edi, 3
    jb SI_Next
    call Crlf
    mov edi, 0
SI_Next:
    inc ecx
    cmp ecx, 9
    jb SI_Loop

    cmp DetExact, 1
    je SI_Done
    mov edx, OFFSET approxMsg
    call WriteString
SI_Done:
    popad
    ret
ShowInverseSteps ENDP

PrintFraction PROC
    pushad
    cmp DetExact, 1
    jne PF_Approx

    fld st(0)                   
    fabs                        
    fld Det
    fabs                         
PF_Gcd:                          
    ftst
    fnstsw ax
    sahf
    je PF_GcdDone
    fxch                         
PF_Rem:
    fprem                        
    fnstsw ax
    sahf
    jp PF_Rem                   
    jmp PF_Gcd                   
PF_GcdDone:
    fstp st(0)                  
    fld Det
    fabs                         
    fdiv st(0), st(1)           
    fxch st(2)                   
    fdiv st(0), st(1)            
    fstp st(1)                 

    fld Det                      
    ftst
    fnstsw ax
    fstp st(0)
    sahf
    jae PF_SignOK
    fchs
PF_SignOK:
    call PrintNum                
    fld1
    fcomp st(1)                 
    fnstsw ax
    sahf
    je PF_WholeNumber
    mov al, '/'
    call WriteChar
    call PrintNum                
    jmp PF_Done
PF_WholeNumber:
    fstp st(0)
    jmp PF_Done

PF_Approx:                      
    fld Det
    fdivp st(1), st(0)
    call WriteFloat
    fstp st(0)
PF_Done:
    popad
    ret
PrintFraction ENDP


; HUSSAIN'S PART ENDS


; MAHAM'S PART STARTS: Output display


Print3x3 PROC
    pushad
    mov ecx, 9                   
    mov edi, 0                  
P3_Loop:
    mov al, 9                  
    call WriteChar
    cmp ebx, 4
    jne P3_LoadQ
    fild DWORD PTR [esi]
    jmp P3_Print
P3_LoadQ:
    fild QWORD PTR [esi]
P3_Print:
    call PrintNum
    add esi, ebx
    inc edi
    cmp edi, 3
    jb P3_Next
    call Crlf                    
    mov edi, 0
P3_Next:
    dec ecx
    jnz P3_Loop
    popad
    ret
Print3x3 ENDP

PrintNum PROC
    pushad
    fld st(0)
    fabs
    fcomp Two63                  
    fnstsw ax
    sahf
    jae PN_TooBig
    fistp Temp64
    mov eax, DWORD PTR Temp64
    mov edx, DWORD PTR Temp64+4
    call Print64
    jmp PN_Done
PN_TooBig:
    call WriteFloat
    fstp st(0)
PN_Done:
    popad
    ret
PrintNum ENDP

Print64 PROC
    pushad
    test edx, edx
    jns P64_Positive
    push eax
    mov al, '-'
    call WriteChar
    pop eax
    neg edx                     
    neg eax
    sbb edx, 0
P64_Positive:
    mov edi, OFFSET digitBuf + 23
    mov BYTE PTR [edi], 0
    mov ebx, 10
P64_Digit:                       
    mov ecx, eax
    mov eax, edx
    xor edx, edx
    div ebx                      
    mov esi, eax
    mov eax, ecx
    div ebx                     
    add dl, '0'
    dec edi
    mov [edi], dl
    mov edx, esi                
    mov ecx, eax
    or ecx, edx
    jnz P64_Digit
    mov edx, edi
    call WriteString
    popad
    ret
Print64 ENDP

END main


; MAHAM'S PART ENDS