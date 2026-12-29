; Currency converter (PKR) - COAL project
; made in emu8086, admin password is 1234

.MODEL SMALL
.STACK 200H

.DATA

; rates in PKR. order is usd, eur, sar, kwd, jpy, gbp
; (keep same order in the pointer tables below)
rates       DW 289, 305, 77, 955, 2, 350

; address tables, so we pick a name by index instead of many CMPs
code_ptr    DW OFFSET c_usd, OFFSET c_eur, OFFSET c_sar
            DW OFFSET c_kwd, OFFSET c_jpy, OFFSET c_gbp
desc_ptr    DW OFFSET d_usd, OFFSET d_eur, OFFSET d_sar
            DW OFFSET d_kwd, OFFSET d_jpy, OFFSET d_gbp
country_ptr DW OFFSET nb_pak, OFFSET nb_usa, OFFSET nb_eur
            DW OFFSET nb_ksa, OFFSET nb_kwt, OFFSET nb_jpn, OFFSET nb_uk

c_usd DB 'USD$'
c_eur DB 'EUR$'
c_sar DB 'SAR$'
c_kwd DB 'KWD$'
c_jpy DB 'JPY$'
c_gbp DB 'GBP$'
d_usd DB 'US Dollar$'
d_eur DB 'Euro$'
d_sar DB 'Saudi Riyal$'
d_kwd DB 'Kuwaiti Dinar$'
d_jpy DB 'Japanese Yen$'
d_gbp DB 'British Pound$'

; screen messages
msg_title DB '+==========================================+',0DH,0AH
          DB '|        CURRENCY CONVERTER  (PKR)         |',0DH,0AH
          DB '+==========================================+',0DH,0AH,'$'
msg_menu  DB 0DH,0AH,' 1. Convert PKR to Foreign Currency',0DH,0AH
          DB ' 2. Convert Foreign Currency to PKR',0DH,0AH
          DB ' 3. View Exchange Rates',0DH,0AH
          DB ' 4. Compare PKR in ALL Currencies',0DH,0AH
          DB ' 5. Conversion History',0DH,0AH
          DB ' 6. Update a Rate (Admin)',0DH,0AH
          DB ' 7. Find Nearby Exchange Office + MAP',0DH,0AH
          DB ' 8. Exit',0DH,0AH,'$'
msg_count DB 0DH,0AH,' Conversions this session: $'
msg_choice DB 0DH,0AH,' Enter your choice (1-8): $'
msg_badchoice DB 0DH,0AH,' Invalid choice! Enter 1-8.',0DH,0AH,'$'

msg_h_to_f DB 0DH,0AH,' --- PKR TO FOREIGN CURRENCY ---',0DH,0AH,0DH,0AH,'$'
msg_h_to_p DB 0DH,0AH,' --- FOREIGN CURRENCY TO PKR ---',0DH,0AH,0DH,0AH,'$'
msg_h_rates DB 0DH,0AH,' --- EXCHANGE RATES ---',0DH,0AH,0DH,0AH,'$'
msg_h_all  DB 0DH,0AH,' --- COMPARE ALL CURRENCIES ---',0DH,0AH,0DH,0AH,'$'
msg_h_hist DB 0DH,0AH,' --- HISTORY (last 5 conversions) ---',0DH,0AH,0DH,0AH,'$'
msg_h_adm  DB 0DH,0AH,' --- ADMIN: UPDATE A RATE ---',0DH,0AH,0DH,0AH,'$'
msg_h_near DB 0DH,0AH,' --- NEARBY EXCHANGE FINDER ---',0DH,0AH,0DH,0AH,'$'

msg_pickcur DB 0DH,0AH,' Select currency (1-6): $'
msg_badcur  DB 0DH,0AH,' Invalid currency! Choose 1-6.',0DH,0AH,'$'
msg_amount  DB ' Enter amount (whole number 1-65535): $'
msg_badamt  DB ' Invalid amount! Use digits only (1 to 65535).',0DH,0AH,'$'
msg_result  DB ' Result: $'
msg_nohist  DB ' No conversions yet.',0DH,0AH,'$'
msg_wait    DB 0DH,0AH,' Press any key to continue...$'
msg_bye     DB 0DH,0AH,' Thank you for using the Currency Converter!',0DH,0AH,'$'

msg_pass    DB ' Enter 4-digit password (no Enter needed): $'
msg_denied  DB ' Wrong password!',0DH,0AH,'$'
msg_granted DB ' Access granted.',0DH,0AH,0DH,0AH,'$'
msg_newrate DB ' Enter new rate in PKR (1-5000): $'
msg_badrate DB ' Invalid rate! Must be between 1 and 5000.',0DH,0AH,'$'
msg_updated DB ' Rate updated successfully!',0DH,0AH,'$'

msg_countries DB ' Choose the country you are in / travelling to:',0DH,0AH,0DH,0AH
          DB ' 1. Pakistan',0DH,0AH
          DB ' 2. USA',0DH,0AH
          DB ' 3. Europe (Euro countries)',0DH,0AH
          DB ' 4. Saudi Arabia',0DH,0AH
          DB ' 5. Kuwait',0DH,0AH
          DB ' 6. Japan',0DH,0AH
          DB ' 7. United Kingdom',0DH,0AH,'$'
msg_pickcountry DB 0DH,0AH,' Select country (1-7): $'
msg_badcountry  DB 0DH,0AH,' Invalid country! Choose 1-7.',0DH,0AH,'$'
msg_tip1 DB 0DH,0AH,' TIP: compare 2-3 counters, use licensed offices, take a receipt.$'
msg_maphead DB ' SCHEMATIC MAP (not to scale, numbers match the list below):',0DH,0AH,'$'

; maps for option 7, numbers match the place lists
map_ptr     DW OFFSET map_pak, OFFSET map_usa, OFFSET map_eur
            DW OFFSET map_ksa, OFFSET map_kwt, OFFSET map_jpn, OFFSET map_uk

map_pak DB ' +----------------------------------------------+',0DH,0AH
        DB ' | N ^                      [3] Islamabad       |',0DH,0AH
        DB ' |  |                       [4] Rawalpindi      |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                                [2] Lahore    |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |        [1] Karachi                           |',0DH,0AH
        DB ' |                        ~ Arabian Sea ~       |',0DH,0AH
        DB ' +----------------------------------------------+',0DH,0AH,'$'

map_usa DB ' +----------------------------------------------+',0DH,0AH
        DB ' | N ^                                          |',0DH,0AH
        DB ' |  |               [3] Chicago                 |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                               [1] New York   |',0DH,0AH
        DB ' |   [2] Los Angeles                            |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' | Pacific Ocean              Atlantic Ocean    |',0DH,0AH
        DB ' +----------------------------------------------+',0DH,0AH,'$'

map_eur DB ' +----------------------------------------------+',0DH,0AH
        DB ' | N ^                                          |',0DH,0AH
        DB ' |  |                       [2] Frankfurt       |',0DH,0AH
        DB ' |     [1] Paris                                |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                        [3] Rome              |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |  Atlantic              Mediterranean Sea     |',0DH,0AH
        DB ' +----------------------------------------------+',0DH,0AH,'$'

map_ksa DB ' +----------------------------------------------+',0DH,0AH
        DB ' | N ^                                          |',0DH,0AH
        DB ' |  |                        ~ Arabian Gulf ~   |',0DH,0AH
        DB ' |    [2] Jeddah                                |',0DH,0AH
        DB ' |    [3] Makkah          [1] Riyadh            |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |  ~ Red Sea ~                                 |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' +----------------------------------------------+',0DH,0AH,'$'

map_kwt DB ' +----------------------------------------------+',0DH,0AH
        DB ' | N ^                                          |',0DH,0AH
        DB ' |  |                        ~ Arabian Gulf ~   |',0DH,0AH
        DB ' |            [1] Kuwait City                   |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                          [2] Salmiya         |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' +----------------------------------------------+',0DH,0AH,'$'

map_jpn DB ' +----------------------------------------------+',0DH,0AH
        DB ' | N ^      ~ Sea of Japan ~                    |',0DH,0AH
        DB ' |  |                             [1] Tokyo     |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                  [3] Kyoto                   |',0DH,0AH
        DB ' |          [2] Osaka                           |',0DH,0AH
        DB ' |                                              |',0DH,0AH
        DB ' |                          ~ Pacific Ocean ~   |',0DH,0AH
        DB ' +----------------------------------------------+',0DH,0AH,'$'

map_uk DB ' +----------------------------------------------+',0DH,0AH
       DB ' | N ^                  [3] Edinburgh           |',0DH,0AH
       DB ' |  |                                           |',0DH,0AH
       DB ' |                                  North Sea   |',0DH,0AH
       DB ' |              [2] Manchester                  |',0DH,0AH
       DB ' | Atlantic                                     |',0DH,0AH
       DB ' |                              [1] London      |',0DH,0AH
       DB ' |                                              |',0DH,0AH
       DB ' +----------------------------------------------+',0DH,0AH,'$'

; places for each country
nb_pak DB ' PAKISTAN - exchange counters are common at:',0DH,0AH
       DB '  [1] Karachi    : Jinnah Intl Airport, Saddar, Clifton',0DH,0AH
       DB '  [2] Lahore     : Allama Iqbal Intl Airport, Gulberg, Mall Road',0DH,0AH
       DB '  [3] Islamabad  : Islamabad Intl Airport, Blue Area, F-7 Markaz',0DH,0AH
       DB '  [4] Rawalpindi : Saddar, Bank Road, Commercial Market',0DH,0AH,'$'
nb_usa DB ' USA - exchange counters are common at:',0DH,0AH
       DB '  [1] New York    : JFK and Newark Airports, Midtown / Times Square',0DH,0AH
       DB '  [2] Los Angeles : LAX Airport, Downtown LA',0DH,0AH
       DB '  [3] Chicago     : O',27H,'Hare Airport, The Loop (downtown)',0DH,0AH,'$'
nb_eur DB ' EUROPE (Euro) - exchange counters are common at:',0DH,0AH
       DB '  [1] Paris     : Charles de Gaulle Airport, Champs-Elysees',0DH,0AH
       DB '  [2] Frankfurt : Frankfurt Airport, Main Station (Hauptbahnhof)',0DH,0AH
       DB '  [3] Rome      : Fiumicino Airport, Termini Station',0DH,0AH,'$'
nb_ksa DB ' SAUDI ARABIA - exchange counters are common at:',0DH,0AH
       DB '  [1] Riyadh : King Khalid Intl Airport, Olaya Street',0DH,0AH
       DB '  [2] Jeddah : King Abdulaziz Intl Airport, Tahlia Street',0DH,0AH
       DB '  [3] Makkah : shops and markets around the Haram area',0DH,0AH,'$'
nb_kwt DB ' KUWAIT - exchange counters are common at:',0DH,0AH
       DB '  [1] Kuwait City : Kuwait Intl Airport, Sharq, Souq Al-Mubarakiya',0DH,0AH
       DB '  [2] Salmiya     : Salem Al-Mubarak Street',0DH,0AH,'$'
nb_jpn DB ' JAPAN - exchange counters are common at:',0DH,0AH
       DB '  [1] Tokyo : Narita and Haneda Airports, Shinjuku, Ginza',0DH,0AH
       DB '  [2] Osaka : Kansai Intl Airport, Namba',0DH,0AH
       DB '  [3] Kyoto : Kyoto Station area',0DH,0AH,'$'
nb_uk  DB ' UNITED KINGDOM - exchange counters are common at:',0DH,0AH
       DB '  [1] London     : Heathrow Airport, Oxford Street, Post Office branches',0DH,0AH
       DB '  [2] Manchester : Manchester Airport, City Centre',0DH,0AH
       DB '  [3] Edinburgh  : Edinburgh Airport, Princes Street',0DH,0AH,'$'

s_pkr_eq  DB ' PKR = $'
s_pkr     DB ' PKR$'
s_eq      DB ' = $'
s_dotsp   DB '. $'
s_dash    DB ' - $'
s_rateis  DB '  : 1 = $'
s_refrate DB 0DH,0AH,' Reference rate in this program: 1$'

pass_str  DB '1234'

; variables
v_dir   DB 0
v_cur   DB 0
v_amt   DW 0
v_rate  DW 0
bad     DB 0
digits  DB 0

; history, last 5 only
h_dir   DB 5 DUP(0)
h_cur   DB 5 DUP(0)
h_amt   DW 5 DUP(0)
h_rate  DW 5 DUP(0)
hist_count DB 0
hist_next  DB 0
total_conv DW 0
hs_i    DB 0
pass_ok DB 0
tries   DB 0

.CODE

; main menu
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

MENU_LOOP:
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_menu
    CALL PRINT_STR
    LEA DX, msg_count
    CALL PRINT_STR
    MOV AX, total_conv
    MOV DX, 0
    CALL PRINT_NUM
    LEA DX, msg_choice
    CALL PRINT_STR
    CALL GET_KEY

    CMP AL, '1'
    JNE TRY2
    MOV v_dir, 1
    CALL DO_CONVERT
    JMP MENU_LOOP
TRY2:
    CMP AL, '2'
    JNE TRY3
    MOV v_dir, 2
    CALL DO_CONVERT
    JMP MENU_LOOP
TRY3:
    CMP AL, '3'
    JNE TRY4
    CALL DO_RATES
    JMP MENU_LOOP
TRY4:
    CMP AL, '4'
    JNE TRY5
    CALL DO_COMPARE
    JMP MENU_LOOP
TRY5:
    CMP AL, '5'
    JNE TRY6
    CALL DO_HISTORY
    JMP MENU_LOOP
TRY6:
    CMP AL, '6'
    JNE TRY7
    CALL DO_ADMIN
    JMP MENU_LOOP
TRY7:
    CMP AL, '7'
    JNE TRY8
    CALL DO_NEARBY
    JMP MENU_LOOP
TRY8:
    CMP AL, '8'
    JNE WRONG
    JMP QUIT
WRONG:
    LEA DX, msg_badchoice
    CALL PRINT_STR
    CALL WAIT_KEY
    JMP MENU_LOOP

QUIT:
    LEA DX, msg_bye
    CALL PRINT_STR
    MOV AH, 4CH             ; back to dos
    INT 21H
MAIN ENDP

; clears screen, white on blue
CLEAR_SCREEN PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV AX, 0600H
    MOV BH, 1FH
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H
    MOV AH, 02H
    MOV BH, 00H
    MOV DX, 0000H
    INT 10H
    POP DX
    POP CX
    POP BX
    POP AX
    RET
CLEAR_SCREEN ENDP

; small helpers so we dont repeat int 21h everywhere
PRINT_STR PROC
    PUSH AX
    MOV AH, 9
    INT 21H
    POP AX
    RET
PRINT_STR ENDP

PRINT_CHAR PROC
    PUSH AX
    MOV AH, 2
    INT 21H
    POP AX
    RET
PRINT_CHAR ENDP

NEWLINE PROC
    PUSH AX
    PUSH DX
    MOV DL, 0DH
    CALL PRINT_CHAR
    MOV DL, 0AH
    CALL PRINT_CHAR
    POP DX
    POP AX
    RET
NEWLINE ENDP

GET_KEY PROC
    MOV AH, 1
    INT 21H
    RET
GET_KEY ENDP

WAIT_KEY PROC
    PUSH AX
    PUSH DX
    LEA DX, msg_wait
    CALL PRINT_STR
    MOV AH, 8               ; no echo
    INT 21H
    POP DX
    POP AX
    RET
WAIT_KEY ENDP

; prints number in DX:AX
; keeps dividing by 10 and pushes each digit, then pops them
; so they come out in the right order.
; divided in 2 steps (high word first) otherwise DIV overflows
PRINT_NUM PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV BX, 10
    MOV CX, 0
PN_DIVIDE:
    MOV SI, AX
    MOV AX, DX
    MOV DX, 0
    DIV BX
    XCHG AX, SI
    DIV BX
    PUSH DX
    INC CX
    MOV DX, SI
    CMP AX, 0
    JNE PN_DIVIDE
    CMP DX, 0
    JNE PN_DIVIDE
PN_SHOW:
    POP DX
    ADD DL, '0'
    CALL PRINT_CHAR
    LOOP PN_SHOW
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_NUM ENDP

; reads number till enter, result in AX
; CF=1 means user typed something wrong
READ_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    MOV BX, 0
    MOV bad, 0
    MOV digits, 0
RN_LOOP:
    MOV AH, 1
    INT 21H
    CMP AL, 0DH             ; enter key
    JE RN_END
    CMP AL, '0'
    JB RN_BAD
    CMP AL, '9'
    JA RN_BAD
    SUB AL, '0'
    MOV AH, 0
    MOV CX, AX
    MOV AX, BX
    MOV DX, 10
    MUL DX
    CMP DX, 0
    JNE RN_BAD
    ADD AX, CX
    JC RN_BAD               ; went over 65535
    MOV BX, AX
    INC digits
    JMP RN_LOOP
RN_BAD:
    MOV bad, 1
    JMP RN_LOOP
RN_END:
    CMP bad, 1
    JE RN_ERROR
    CMP digits, 0
    JE RN_ERROR
    MOV AX, BX
    POP DX
    POP CX
    POP BX
    CLC
    RET
RN_ERROR:
    MOV AX, 0
    POP DX
    POP CX
    POP BX
    STC
    RET
READ_NUM ENDP

; prints USD/EUR etc for v_cur
PRINT_CURCODE PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV DL, ' '
    CALL PRINT_CHAR
    MOV AL, v_cur
    MOV AH, 0
    SHL AX, 1
    MOV SI, AX
    MOV DX, code_ptr[SI]
    CALL PRINT_STR
    POP SI
    POP DX
    POP AX
    RET
PRINT_CURCODE ENDP

LOAD_RATE PROC
    PUSH AX
    PUSH SI
    MOV AL, v_cur
    MOV AH, 0
    SHL AX, 1
    MOV SI, AX
    MOV AX, rates[SI]
    MOV v_rate, AX
    POP SI
    POP AX
    RET
LOAD_RATE ENDP

; rate list
SHOW_RATES PROC
    PUSH AX
    PUSH BX
    PUSH DX
    PUSH SI
    MOV BX, 0
SR_LOOP:
    MOV DL, BL
    ADD DL, '1'
    CALL PRINT_CHAR
    LEA DX, s_dotsp
    CALL PRINT_STR
    MOV SI, BX
    SHL SI, 1               ; words are 2 bytes
    MOV DX, code_ptr[SI]
    CALL PRINT_STR
    LEA DX, s_dash
    CALL PRINT_STR
    MOV DX, desc_ptr[SI]
    CALL PRINT_STR
    LEA DX, s_rateis
    CALL PRINT_STR
    MOV AX, rates[SI]
    MOV DX, 0
    CALL PRINT_NUM
    LEA DX, s_pkr
    CALL PRINT_STR
    CALL NEWLINE
    INC BX
    CMP BX, 6
    JB SR_LOOP
    POP SI
    POP DX
    POP BX
    POP AX
    RET
SHOW_RATES ENDP

PICK_CURRENCY PROC
    LEA DX, msg_pickcur
    CALL PRINT_STR
    CALL GET_KEY
    CMP AL, '1'
    JB PK_BAD
    CMP AL, '6'
    JA PK_BAD
    SUB AL, '1'
    MOV v_cur, AL
    CALL NEWLINE
    CLC
    RET
PK_BAD:
    LEA DX, msg_badcur
    CALL PRINT_STR
    STC
    RET
PICK_CURRENCY ENDP

; prints one conversion. used by convert, compare and history
; set v_dir, v_cur, v_amt, v_rate before calling
DISPLAY_CONV PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    CMP v_dir, 1
    JNE DCV_FOREIGN

    MOV AX, v_amt
    MOV DX, 0
    CALL PRINT_NUM
    LEA DX, s_pkr_eq
    CALL PRINT_STR
    MOV AX, v_amt
    MOV DX, 0
    DIV v_rate
    PUSH DX
    MOV DX, 0
    CALL PRINT_NUM
    MOV DL, '.'
    CALL PRINT_CHAR
    POP AX
    MOV CX, 2               ; 2 decimal places
DCV_DIGIT:
    MOV BX, 10
    MUL BX
    DIV v_rate
    PUSH DX
    MOV DL, AL
    ADD DL, '0'
    CALL PRINT_CHAR
    POP AX
    LOOP DCV_DIGIT
    CALL PRINT_CURCODE
    JMP DCV_DONE

DCV_FOREIGN:
    MOV AX, v_amt
    MOV DX, 0
    CALL PRINT_NUM
    CALL PRINT_CURCODE
    LEA DX, s_eq
    CALL PRINT_STR
    MOV AX, v_amt
    MUL v_rate              ; can be bigger than 16 bit, so DX:AX
    CALL PRINT_NUM
    LEA DX, s_pkr
    CALL PRINT_STR
DCV_DONE:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DISPLAY_CONV ENDP

; option 1 and 2
DO_CONVERT PROC
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    CMP v_dir, 1
    JNE DCO_H2
    LEA DX, msg_h_to_f
    JMP DCO_H3
DCO_H2:
    LEA DX, msg_h_to_p
DCO_H3:
    CALL PRINT_STR
    CALL SHOW_RATES
    CALL PICK_CURRENCY
    JC DCO_END
    LEA DX, msg_amount
    CALL PRINT_STR
    CALL READ_NUM
    JC DCO_BADAMT
    CMP AX, 0
    JE DCO_BADAMT
    MOV v_amt, AX
    CALL NEWLINE
    CALL LOAD_RATE
    LEA DX, msg_result
    CALL PRINT_STR
    CALL DISPLAY_CONV
    CALL SAVE_HISTORY
    CALL NEWLINE
    JMP DCO_END
DCO_BADAMT:
    CALL NEWLINE
    LEA DX, msg_badamt
    CALL PRINT_STR
DCO_END:
    CALL WAIT_KEY
    RET
DO_CONVERT ENDP

DO_RATES PROC
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_h_rates
    CALL PRINT_STR
    CALL SHOW_RATES
    CALL WAIT_KEY
    RET
DO_RATES ENDP

; option 4
DO_COMPARE PROC
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_h_all
    CALL PRINT_STR
    LEA DX, msg_amount
    CALL PRINT_STR
    CALL READ_NUM
    JC DCM_BAD
    CMP AX, 0
    JE DCM_BAD
    MOV v_amt, AX
    MOV v_dir, 1
    CALL NEWLINE
    MOV v_cur, 0
DCM_LOOP:
    CALL LOAD_RATE
    CALL DISPLAY_CONV
    CALL NEWLINE
    INC v_cur
    CMP v_cur, 6
    JB DCM_LOOP
    JMP DCM_END
DCM_BAD:
    CALL NEWLINE
    LEA DX, msg_badamt
    CALL PRINT_STR
DCM_END:
    CALL WAIT_KEY
    RET
DO_COMPARE ENDP

; after 5 entries it starts overwriting from slot 0
SAVE_HISTORY PROC
    PUSH AX
    PUSH SI
    MOV AL, hist_next
    MOV AH, 0
    MOV SI, AX
    MOV AL, v_dir
    MOV h_dir[SI], AL
    MOV AL, v_cur
    MOV h_cur[SI], AL
    SHL SI, 1
    MOV AX, v_amt
    MOV h_amt[SI], AX
    MOV AX, v_rate
    MOV h_rate[SI], AX
    INC hist_next
    CMP hist_next, 5
    JNE SH_COUNT
    MOV hist_next, 0
SH_COUNT:
    CMP hist_count, 5
    JE SH_TOTAL
    INC hist_count
SH_TOTAL:
    INC total_conv
    POP SI
    POP AX
    RET
SAVE_HISTORY ENDP

; option 5
DO_HISTORY PROC
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_h_hist
    CALL PRINT_STR
    CMP hist_count, 0
    JNE DH_START
    LEA DX, msg_nohist
    CALL PRINT_STR
    JMP DH_END
DH_START:
    MOV hs_i, 0
DH_LOOP:
    MOV AL, hs_i
    MOV AH, 0
    MOV SI, AX
    MOV AL, h_dir[SI]
    MOV v_dir, AL
    MOV AL, h_cur[SI]
    MOV v_cur, AL
    SHL SI, 1
    MOV AX, h_amt[SI]
    MOV v_amt, AX
    MOV AX, h_rate[SI]
    MOV v_rate, AX
    MOV DL, hs_i
    ADD DL, '1'
    CALL PRINT_CHAR
    LEA DX, s_dotsp
    CALL PRINT_STR
    CALL DISPLAY_CONV
    CALL NEWLINE
    INC hs_i
    MOV AL, hs_i
    CMP AL, hist_count
    JB DH_LOOP
DH_END:
    CALL WAIT_KEY
    RET
DO_HISTORY ENDP

; option 6 - change rate, 3 tries for password
DO_ADMIN PROC
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_h_adm
    CALL PRINT_STR
    MOV tries, 3
DA_TRY:
    LEA DX, msg_pass
    CALL PRINT_STR
    MOV SI, 0
    MOV pass_ok, 1
DA_KEY:
    MOV AH, 8
    INT 21H
    CMP AL, pass_str[SI]
    JE DA_MATCH
    MOV pass_ok, 0
DA_MATCH:
    MOV DL, '*'
    CALL PRINT_CHAR
    INC SI
    CMP SI, 4
    JB DA_KEY
    CALL NEWLINE
    CMP pass_ok, 1
    JE DA_GRANTED
    LEA DX, msg_denied
    CALL PRINT_STR
    DEC tries
    JNZ DA_TRY
    JMP DA_END

DA_GRANTED:
    LEA DX, msg_granted
    CALL PRINT_STR
    CALL SHOW_RATES
    CALL PICK_CURRENCY
    JC DA_END
    LEA DX, msg_newrate
    CALL PRINT_STR
    CALL READ_NUM
    JC DA_BADRATE
    CMP AX, 0
    JE DA_BADRATE
    CMP AX, 5000            ; max rate allowed
    JA DA_BADRATE
    MOV BX, AX
    MOV AL, v_cur
    MOV AH, 0
    SHL AX, 1
    MOV SI, AX
    MOV rates[SI], BX
    CALL NEWLINE
    LEA DX, msg_updated
    CALL PRINT_STR
    JMP DA_END
DA_BADRATE:
    CALL NEWLINE
    LEA DX, msg_badrate
    CALL PRINT_STR
DA_END:
    CALL WAIT_KEY
    RET
DO_ADMIN ENDP

; option 7 - map and exchange places
DO_NEARBY PROC
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_h_near
    CALL PRINT_STR
    LEA DX, msg_countries
    CALL PRINT_STR
    LEA DX, msg_pickcountry
    CALL PRINT_STR
    CALL GET_KEY
    CMP AL, '1'
    JB NB_BAD
    CMP AL, '7'
    JA NB_BAD
    MOV BL, AL
    SUB AL, '1'
    MOV AH, 0
    SHL AX, 1
    MOV SI, AX
    CALL CLEAR_SCREEN
    LEA DX, msg_title
    CALL PRINT_STR
    LEA DX, msg_maphead
    CALL PRINT_STR
    MOV DX, map_ptr[SI]
    CALL PRINT_STR
    MOV DX, country_ptr[SI]
    CALL PRINT_STR
    CMP BL, '1'
    JE NB_TIPS
    LEA DX, s_refrate
    CALL PRINT_STR
    MOV AL, BL
    SUB AL, '2'
    MOV v_cur, AL
    CALL PRINT_CURCODE
    LEA DX, s_eq
    CALL PRINT_STR
    CALL LOAD_RATE
    MOV AX, v_rate
    MOV DX, 0
    CALL PRINT_NUM
    LEA DX, s_pkr
    CALL PRINT_STR
NB_TIPS:
    LEA DX, msg_tip1
    CALL PRINT_STR
    JMP NB_END
NB_BAD:
    LEA DX, msg_badcountry
    CALL PRINT_STR
NB_END:
    CALL WAIT_KEY
    RET
DO_NEARBY ENDP

END MAIN