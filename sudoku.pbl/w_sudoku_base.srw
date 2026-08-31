forward
global type w_sudoku_base from window
end type
type cb_options from commandbutton within w_sudoku_base
end type
type cb_switch from commandbutton within w_sudoku_base
end type
type cb_step from commandbutton within w_sudoku_base
end type
type cb_help from commandbutton within w_sudoku_base
end type
type cb_clear from commandbutton within w_sudoku_base
end type
type cb_load from commandbutton within w_sudoku_base
end type
type cb_save from commandbutton within w_sudoku_base
end type
type cb_solve from commandbutton within w_sudoku_base
end type
type cb_start from commandbutton within w_sudoku_base
end type
type r_1 from rectangle within w_sudoku_base
end type
type ln_vert_thin_1 from line within w_sudoku_base
end type
type ln_vert_thin_2 from line within w_sudoku_base
end type
type ln_vert_thin_3 from line within w_sudoku_base
end type
type ln_vert_thin_4 from line within w_sudoku_base
end type
type ln_vert_thin_5 from line within w_sudoku_base
end type
type ln_vert_thin_6 from line within w_sudoku_base
end type
type ln_vert_thick_1 from line within w_sudoku_base
end type
type ln_vert_thick_2 from line within w_sudoku_base
end type
type ln_horiz_thin_1 from line within w_sudoku_base
end type
type ln_horiz_thin_2 from line within w_sudoku_base
end type
type ln_horiz_thick_1 from line within w_sudoku_base
end type
type ln_horiz_thin_3 from line within w_sudoku_base
end type
type ln_horiz_thin_4 from line within w_sudoku_base
end type
type ln_horiz_thick_2 from line within w_sudoku_base
end type
type ln_horiz_thin_5 from line within w_sudoku_base
end type
type ln_horiz_thin_6 from line within w_sudoku_base
end type
end forward

global type w_sudoku_base from window
integer width = 2578
integer height = 2288
boolean titlebar = true
string title = "Sudoku Solver"
boolean controlmenu = true
windowtype windowtype = response!
long backcolor = 16777215
boolean toolbarvisible = false
boolean center = true
event ue_tabpressed pbm_keydown
event ue_char pbm_char
event ue_key pbm_keydown
cb_options cb_options
cb_switch cb_switch
cb_step cb_step
cb_help cb_help
cb_clear cb_clear
cb_load cb_load
cb_save cb_save
cb_solve cb_solve
cb_start cb_start
r_1 r_1
ln_vert_thin_1 ln_vert_thin_1
ln_vert_thin_2 ln_vert_thin_2
ln_vert_thin_3 ln_vert_thin_3
ln_vert_thin_4 ln_vert_thin_4
ln_vert_thin_5 ln_vert_thin_5
ln_vert_thin_6 ln_vert_thin_6
ln_vert_thick_1 ln_vert_thick_1
ln_vert_thick_2 ln_vert_thick_2
ln_horiz_thin_1 ln_horiz_thin_1
ln_horiz_thin_2 ln_horiz_thin_2
ln_horiz_thick_1 ln_horiz_thick_1
ln_horiz_thin_3 ln_horiz_thin_3
ln_horiz_thin_4 ln_horiz_thin_4
ln_horiz_thick_2 ln_horiz_thick_2
ln_horiz_thin_5 ln_horiz_thin_5
ln_horiz_thin_6 ln_horiz_thin_6
end type
global w_sudoku_base w_sudoku_base

type prototypes
Function UnsignedLong GetLastError() Library "Kernel32.dll"

Function UnsignedLong FormatMessage( &
  UnsignedLong dwFlags, &
  Long lpSource, &
  UnsignedLong dwMessageId, &
  UnsignedLong dwLanguageId, &
  Ref String lpBuffer, &
  UnsignedLong nSize, &
  Long Arguments) Library "Kernel32.dll" Alias for "FormatMessageW" 

Function long ShellExecute( long hwnd, string lpOperation, string lpFile, string lpParameters, string lpDirectory, integer nShowCmd ) &
	Library "shell32.dll" alias for "ShellExecuteW"

Subroutine Sleep(long dwMilliseconds) Library "kernel32.dll"
end prototypes

type variables
// Most of our instance variables are inherited from w_sudoku_base

// positions for placing the squares at a given col index (for liXpositions) or row index (for liYpositions)
int iiXpositions[] = { 9, 279,549,823,1093,1367,1641,1911,2181 }
int iiYpositions[] = { 8, 208, 404, 604, 800, 996, 1196, 1392, 1588 }

u_square_base iuSquares[9, 9] // first index is row, 2nd is column
u_square_base iuColumns[9, 9] // first index is column, 2nd is row
u_square_base iuBoxes[9, 9] // first index is which 9x9 box of squares, 2nd is square within that

int iiRowsCols // number of rows and columns in the puzzle - could be 6 or 9

// indexes for determining which array to use when doing actions that can be done on any of the above three 9x9 arrays
constant int ROW_TYPE 	= 1
constant int COL_TYPE		= 2
constant int BOX_TYPE		= 3

int iiClickedRow, iiClickedCol

// Values we use for the aFlag arg in GetFileOpen/SaveName
constant int OFN_EXPLORER = 2
constant int OFN_FILEMUSTEXIST = 4
constant int OFN_NOCHANGEDIR = 7
constant int OFN_OVERWRITEPROMPT = 14

String isSaveFile // full pathname of any previously-saved file with the Save button

constant UnsignedLong FORMAT_MESSAGE_FROM_SYSTEM = 4096 // used with external method FormatMessage

boolean ibStarted // have we clicked the Start button (and not done a Clear) - locks original results
boolean ibStepping // are we working step by step with messages after every step
boolean ibOldSquares = FALSE // if TRUE, use u_square, if FALSE, use u_square_dw (which is faster!)

// used in timing
long ilPausesDuration
time itStart, itEnd

end variables

forward prototypes
public subroutine wf_rowcol_to_box (integer airow, integer aicol, ref integer aiboxnum, ref integer aiboxpos)
public function boolean wf_check_allowed_result (integer airow, integer aicol, string asdigit, boolean abverbose)
public subroutine wf_reset_backcolors ()
public subroutine wf_bubble_result (integer airow, integer aicol, string asdigit)
public function string wf_get_last_error_message ()
public subroutine wf_prepare_for_solve ()
public subroutine wf_get_array_of_type (integer aitype, ref u_square_base aarray[9, 9])
public function boolean wf_solve_singleton_squares (ref boolean abnonepossible)
public function boolean wf_solve_row_col_box (ref u_square_base auarray[9, 9], integer aifirstindex, integer aidigit)
public function boolean wf_solve_rows_cols_boxes (ref boolean abstop, ref boolean abnonepossible)
public function boolean wf_is_puzzle_solved ()
public subroutine wf_full_solve ()
public subroutine wf_clear_selection ()
public function boolean wf_handle_navigation_keys (keycode key, unsignedlong keyflags)
public function boolean wf_main_solve_steps (ref boolean abdone, ref boolean abstop, ref boolean abnonepossible)
public subroutine wf_set_redraw_all (boolean abredraw)
public subroutine wf_open ()
private function boolean wf_is_puzzle_clear ()
private subroutine wf_clear_all ()
public subroutine wf_copilot_alt_solution ()
end prototypes

public subroutine wf_rowcol_to_box (integer airow, integer aicol, ref integer aiboxnum, ref integer aiboxpos);/* Convert a row and column number to a box number and box position - both values 1 to iiRowsCols.
 * When it's a 9x9 Sudoku:
 *    Box number 1 is the top-left iiRowsCols squares, box 2 is the top-centre iiRowsCols, box 3 is the top-right iiRowsCols, 
 *    box 4 is the middle-left iiRowsCols, etc.
 * When it's a 6x6 Sudoku:
 *     Box number 1 top left 3 colums x top 2 rows, box 2 is the 3 columns to the right of that, box 3 is the left 3 columns
 *     and rows 4-5, etc.
 * Box position is the sequential position 1-iiRowsCols within the box.
 */

// This is implemented by the inheriting windows
end subroutine

public function boolean wf_check_allowed_result (integer airow, integer aicol, string asdigit, boolean abverbose);// Check whether asDigit is a valid result in the square aiRow, aiCol - i.e. it isn't already present in that square's row, column or 
// 3x3 box.
// If abVerbose, give a message if it's not allowed.
// Return TRUE if it's allowed, FALSE if not.

int i
u_square_base lSquare, lBoxSquare

if asDigit = "" then return TRUE // clearing is always allowed

// check in this row
for i = 1 to iiRowsCols
	lSquare = iuSquares[aiRow, i]
	if i <> aiCol and lSquare.ibResultVisible and lSquare.uf_result_text() = asDigit then
		if abVerbose then
			MessageBox("Sudoku", "You cannot put a " + asDigit + " in this square, because it already occurs in another " + &
													 	"square in the same row.")
		end if
		return FALSE
	end if
next

// check in this column
for i = 1 to iiRowsCols
	lSquare = iuSquares[i, aiCol]
	if i <> aiRow and lSquare.ibResultVisible and lSquare.uf_result_text() = asDigit then
		if abVerbose then
			MessageBox("Sudoku", "You cannot put a " + asDigit + " in this square, because it already occurs in another " + &
													 	"square in the same column.")
		end if
		return FALSE
	end if
next

// check in this 3x3 or 3x2 box
lSquare = iuSquares[aiRow, aiCol]
for i = 1 to iiRowsCols
	lBoxSquare = iuBoxes[lSquare.iiBox, i]
	if lBoxSquare.iiRow <> aiRow and lBoxSquare.iiCol <> aiCol and lBoxSquare.ibResultVisible and &
			lBoxSquare.uf_result_text() = asDigit then
		if abVerbose then
			MessageBox("Sudoku", "You cannot put a " + asDigit + " in this square, because it already occurs in another " + &
													 	"square in the same 3 x 3 box.")
		end if
		return FALSE
	end if
next

return TRUE // it's OK!
end function

public subroutine wf_reset_backcolors ();// Reset the colours on all squares to the standard buttonface or white

int row, col

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		iuSquares[row, col].uf_reset_color()
	next
next
end subroutine

public subroutine wf_bubble_result (integer airow, integer aicol, string asdigit);// After enter a valid result digit asDigit in square aiRow, aiCol, bubble it out: remove it from the 
// 1 to iiRowsCols digits that are considered possible in all other squares in its row, column and block

int liDigit
int i
u_square_base lSquare, lBoxSquare
StaticText lSt

liDigit = Integer(asDigit)

if asDigit = "" then return // no effect

// check in this row
for i = 1 to iiRowsCols
	lSquare = iuSquares[aiRow, i]
	if i <> aiCol then
		lSquare.uf_set_possible(liDigit, IMPOSSIBLE)
	end if
next

// check in this column
for i = 1 to iiRowsCols
	lSquare = iuSquares[i, aiCol]
	if i <> aiRow then
		lSquare.uf_set_possible(liDigit, IMPOSSIBLE)
	end if
next

// check in this 3x3 or 2x3 box
lSquare = iuSquares[aiRow, aiCol]
for i = 1 to iiRowsCols
	lBoxSquare = iuBoxes[lSquare.iiBox, i]
	if lBoxSquare.iiRow <> aiRow and lBoxSquare.iiCol <> aiCol then
		lBoxSquare.uf_set_possible(liDigit, IMPOSSIBLE)
	end if
next


end subroutine

public function string wf_get_last_error_message ();// Return the text for the last operating system error message

ULong lulRet, lulError
String lsMsg

lulError = GetLastError()
lsMsg = Space(500)

lulRet = FormatMessage(FORMAT_MESSAGE_FROM_SYSTEM, 0, lulError, 0, lsMsg, 500, 0)
if lulRet = 0 then
	return "Unknown error"
else
	return lsMsg
end if

end function

public subroutine wf_prepare_for_solve ();// Prepare for solving the puzzle by re-bubbling all results in squares across their rows, down their columns, and in their boxes.

int row, col
u_square_base lSquare

// First reset all squares with digits in them (or that are empty)
for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		lSquare = iuSquares[row, col]
		if NOT (lSquare.ibResultVisible and lSquare.uf_result_text() > "") then
			lSquare.uf_clear_all()
			lSquare.uf_show_digits()
		end if
	next
next

// Now bubble out all values in squares with results
for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		lSquare = iuSquares[row, col]
		if lSquare.ibResultVisible and lSquare.uf_result_text() > "" then
			wf_bubble_result(row, col, lSquare.uf_result_text())
		end if
	next
next

end subroutine

public subroutine wf_get_array_of_type (integer aitype, ref u_square_base aarray[9, 9]);CHOOSE CASE aiType
	CASE ROW_TYPE
		aArray = iuSquares
	CASE COL_TYPE
		aArray = iuColumns
	CASE BOX_TYPE
		aArray = iuBoxes
	CASE ELSE
		MessageBox("Sudoku", "Internal error: wf_get_array_of_type called with invalid type argument.")
END CHOOSE

end subroutine

public function boolean wf_solve_singleton_squares (ref boolean abnonepossible);// Solve any squares showing the 1-iiRowsCols digits, where only one of those digits is bold (i.e. possible).
// Also set abNonePossible and return FALSE if you hit a square with no possible values (can occur when doing backtracking).
// Return whether or not any squares were solved.

boolean lbSolvedOne
int row, col, i, numVisible, visibleOne
u_square_base lSquare

abNonePossible = FALSE

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		lSquare = iuSquares[row, col]
		if NOT lSquare.ibDigitsVisible then CONTINUE
		numVisible = 0
		visibleOne = 0
		for i = 1 to iiRowsCols
			if lSquare.uf_is_possible(i) then
				numVisible += 1
				if numVisible > 1 then EXIT
				visibleOne = i
			end if
		next
		if numVisible = 1 then
			lSquare.TriggerEvent("ue_bnclicked")
			lSquare.uf_set_result(String(visibleOne), SOLVED)
			if ibStepping then 
				if gbDoSleeps then 
					sleep(500)
					ilPausesDuration += 500
				end if
			elseif gbDoSleeps then 
				sleep(200)
				ilPausesDuration += 200
			end if
			lbSolvedOne = TRUE
		elseif numVisible = 0 then
			abNonePossible = TRUE
			return FALSE
		end if
	next
next

return lbSolvedOne
end function

public function boolean wf_solve_row_col_box (ref u_square_base auarray[9, 9], integer aifirstindex, integer aidigit);// When passed in an array where the first index is rows, columns, or boxes, work through row/col/box number aiFirstIndex,
// looking for an unsolved square where the digit aiDigit only occurs in one of the iiRowsCols squares, and if found, solve it.
// Return whether or not anything was solved.

boolean lbSolvedOne
int secondIndex, numOccurrences, occurrenceIndex
u_square_base lSquare
StaticText lSt

numOccurrences = 0
occurrenceIndex = 0
for secondIndex = 1 to iiRowsCols
	lSquare = auArray[aiFirstIndex, secondIndex]
	if NOT lSquare.ibDigitsVisible then CONTINUE
	if lSquare.uf_is_possible(aiDigit) then
		numOccurrences++
		if numOccurrences > 1 then EXIT
		occurrenceIndex = secondIndex
	end if
next
if numOccurrences = 1 then
	lSquare = auArray[aiFirstIndex, occurrenceIndex]
	lSquare.TriggerEvent("ue_bnclicked")
	lSquare.uf_set_result(String(aiDigit), SOLVED)
	if ibStepping then 
		if gbDoSleeps then 
			sleep(500)
			ilPausesDuration += 500
		end if
	elseif gbDoSleeps then 
		sleep(200)
		ilPausesDuration += 200
	end if
	lbSolvedOne = TRUE
end if

return lbSolvedOne
end function

public function boolean wf_solve_rows_cols_boxes (ref boolean abstop, ref boolean abnonepossible);// For all rows, all columns, and all boxes, look for an unsolved digit in that row/col/box that only occurs once, and solve it.
// If you hit a square with no digits possible, set abNonePossible to TRUE and return FALSE
// Return whether any were solved.
// Set abStop to true if you are stepping, you give progress message, and they ask to stop.

boolean lbSolvedAny
int firstIndex, i

abStop = FALSE

for firstIndex = 1 to iiRowsCols
	for i = 1 to iiRowsCols
		lbSolvedAny = lbSolvedAny OR wf_solve_row_col_box(iuSquares, firstIndex, i)
	next
	if NOT wf_is_puzzle_solved() and ibStepping then
		if MessageBox("Sudoku", "Did step to solve any squares where one digit was only possible in one square of row " + &
									String(firstIndex) + ".~n~nContinue stepping?", Information!, YesNo!) <> 1 then 
			abStop = TRUE
			return lbSolvedAny
		end if
	end if
next

for firstIndex = 1 to iiRowsCols
	for i = 1 to iiRowsCols
		lbSolvedAny = lbSolvedAny OR wf_solve_row_col_box(iuColumns, firstIndex, i)
	next
	if NOT wf_is_puzzle_solved() and ibStepping then
		if MessageBox("Sudoku", "Did step to solve any squares where one digit was only possible in one square of column " + &
									String(firstIndex) + ".~n~nContinue stepping?", Information!, YesNo!) <> 1 then 
			abStop = TRUE
			return lbSolvedAny
		end if
	end if
next

for firstIndex = 1 to iiRowsCols
	for i = 1 to iiRowsCols
		lbSolvedAny = lbSolvedAny OR wf_solve_row_col_box(iuBoxes, firstIndex, i)
	next
	if NOT wf_is_puzzle_solved() and ibStepping then
		if MessageBox("Sudoku", "Did step to solve any squares where one digit was only possible in one square of 3x3 box " + &
									String(firstIndex) + " (counting across the boxes then down).~n~nContinue stepping?", Information!, YesNo!) <> 1 then 
			abStop = TRUE
			return lbSolvedAny
		end if
	end if
next

return lbSolvedAny

end function

public function boolean wf_is_puzzle_solved ();// Return whether or not the puzzle is solved

int row, col
u_square_base lSquare

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		lSquare = iuSquares[row, col]
		if NOT (lSquare.ibResultVisible and lSquare.uf_result_text() > "") then 
			return FALSE
		end if
	next
next

return TRUE
end function

public subroutine wf_full_solve ();// Follow a bunch of steps to solve the puzzle.
// Optionally stop between each step with messages, if stepping.

itStart = Now()
wf_set_redraw_all(FALSE)

SetPointer(HourGlass!)

wf_prepare_for_solve()

wf_set_redraw_all(TRUE)

if ibStepping then
	if MessageBox("Sudoku", "Did preparation step - reset possible and impossible digits based on currently solved squares." + &
								"~n~nContinue stepping?", Information!, YesNo!) <> 1 then return
end if

boolean lbSolvedSomething, lbDone, lbStop, lbNonePossible, lbBacktrack, lbReportDuration
time ltStartMessage, ltEndMessage
long llDuration
String lsMessage

lbReportDuration = gbReportDuration

if giMethod <> ONLY_BACKTRACK then
	wf_main_solve_steps(REF lbDone, REF lbStop, REF lbNonePossible)
end if

if NOT (lbDone or lbStop) then
	if giMethod <> SIMPLE_PROMPT_BACKTRACK then lbBacktrack = TRUE
	if NOT lbBacktrack then
		ltStartMessage = Now()
	 	lbBacktrack = MessageBox("Sudoku", &
									"Sorry, the simple solving rules in this program were not able to completely solve the puzzle.~n~n" + &
									"Would you like to have the program use its potentially slow approach of trying all remaining possibilities?", &
									Question!, YesNo!) = 1
		ltEndMessage = Now()
		ilPausesDuration += gf_milliseconds_after(ltStartMessage, ltEndMessage)
	end if
	if lbBacktrack then
		ibStepping = FALSE
		
		if NOT gbUseC and gbShowAttempts then
			ltStartMessage = Now()
			if MessageBox("Sudoku", &
										"Showing the attempted digits when using the PowerBuilder code for the potentially slow approach " + &
										"can make solving it extremely slow!~n~n" + &
										"Are you sure you want to show the attempted digits?", &
										Question!, YesNo!, 2) <> 1 then gbShowAttempts = FALSE
			ltEndMessage = Now()
			ilPausesDuration += gf_milliseconds_after(ltStartMessage, ltEndMessage)
		end if

		nvo_backtrack_base lnv_backtrack
		if gbUseC then
			lnv_backtrack = CREATE nvo_backtrack_c
		else
			lnv_backtrack = CREATE nvo_backtrack_pb
		end if
		
		lnv_backtrack.uf_init(this)
		lnv_backtrack.uf_do_all()
	else
		MessageBox("Sudoku", "You can try solving the rest of it manually.")
		lbReportDuration = FALSE
	end if
end if

if wf_is_puzzle_solved() then
	itEnd = Now()
	llDuration = gf_milliseconds_after(itStart, itEnd) - ilPausesDuration
	lsMessage = "The puzzle has been successfully solved."
	if lbReportDuration and NOT ibStepping then
		lsMessage += "~n~nThat took " + String(llDuration / 1000.0, "##0.00") + " seconds"
		if ilPausesDuration > 0 then lsMessage += ", ignoring any pauses"
		lsMessage += "."
	end if
	MessageBox("Sudoku", lsMessage)
end if


end subroutine

public subroutine wf_clear_selection ();// Clear the selected colour in whichever square (if any) is currently highlighted

if iiClickedRow > 0 and iiClickedCol > 0 then
	iuSquares[iiClickedRow, iiClickedCol].uf_reset_color()
end if

end subroutine

public function boolean wf_handle_navigation_keys (keycode key, unsignedlong keyflags);// Handle moves from the navigation keys.
// Return TRUE if a navigation key was pressed, FALSE otherwise.

int newRow, newCol

newRow = iiClickedRow
newCol   = iiClickedCol

CHOOSE CASE key
// handle navigation through the squares with tab and shift-tab
	CASE KeyTab!
		if keyFlags = 0 then
			newCol++
			if newCol > iiRowsCols then
				newCol = 1
				newRow++
				if newRow > iiRowsCols then
					newRow = 1
				end if
			end if
		elseif keyFlags = 1 /* shifted */ then
			newCol --
			if newCol < 1 then
				newCol = iiRowsCols
				newRow --
				if newRow < 1 then
					newRow = iiRowsCols
				end if
			end if
		else
			return TRUE
		end if
		iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		return TRUE

	// handle the 4 arrow keys
	CASE KeyDownArrow!
		if newRow < iiRowsCols then
			newRow++
			iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		else
			beep(1)
		end if
		return TRUE

	CASE KeyUpArrow!
		if newRow > 1 then
			newRow --
			iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		else
			beep(1)
		end if
		return TRUE

	CASE KeyLeftArrow!
		if newCol > 1 then
			newCol --
			iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
//		else
//			beep(1)
		end if
		return TRUE

	CASE KeyRightArrow!
		if newCol < iiRowsCols then
			newCol++
			iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		else
			beep(1)
		end if
		return TRUE
		
	// PgUp/PgDn go to top or bottom
	CASE KeyPageUp!
		newRow = 1
		iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		return TRUE

	CASE KeyPageDown!
		newRow = iiRowsCols
		iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		return TRUE
		
	// Home/End go to left/right edge
	CASE KeyHome!
		newCol = 1
		iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		return TRUE
		
	CASE KeyEnd!
		newCol = iiRowsCols
		iuSquares[newRow, newCol].TriggerEvent("ue_bnclicked")
		return TRUE

END CHOOSE

return FALSE
end function

public function boolean wf_main_solve_steps (ref boolean abdone, ref boolean abstop, ref boolean abnonepossible);// Do the two regular solving steps in a loop, until nothing further can be done.
// Return whether anything was solved during these steps, and set all of abDone, abStop and abNonePossible.
// Return immediately if abStop or abNonePossible are set.

boolean lbSolvedSomething

do
	lbSolvedSomething = FALSE
	lbSolvedSomething = wf_solve_singleton_squares(REF abNonePossible)
	abDone = wf_is_puzzle_solved()
	if NOT abDone and ibStepping then
		if MessageBox("Sudoku", "Did step to solve any squares with only one possible digit in them." + &
									"~n~nContinue stepping?", Information!, YesNo!) <> 1 then return lbSolvedSomething
	end if
	
	if abDone or abNonePossible then return lbSolvedSomething

	lbSolvedSomething = lbSolvedSomething OR wf_solve_rows_cols_boxes(REF abStop, REF abNonePossible)
	abDone = wf_is_puzzle_solved()
	if abDone or abStop or abNonePossible then return lbSolvedSomething
loop while lbSolvedSomething

return lbSolvedSomething

end function

public subroutine wf_set_redraw_all (boolean abredraw);// Set the window and all of the squares to redraw or not, based on abRedraw.
// Not sure why but I think when turning it off, we should turn off the main window first, before the squares,
//    and vice-verse when turning it back on.

int row, col

if NOT abRedraw then this.SetRedraw(FALSE)

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		iuSquares[row, col].SetRedraw(abRedraw)
	next
next

if abRedraw then this.SetRedraw(TRUE)

end subroutine

public subroutine wf_open ();// Replaces Open event, called after iiRowsCols is set

int row, col, boxNum, boxPos
u_square_base luSquare
u_square luSquares[9, 9]
u_square_dw luSquares_dw[9, 9]

// create the squares, as objects inherited from the base type u_square_base, and initialize them appropriately
for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		if ibOldSquares then
			OpenUserObject(luSquares[row,col], iiXpositions[col] + 46, iiYpositions[row] + 36)
			iuSquares[row, col] = luSquares[row, col]
		else
			OpenUserObject(luSquares_dw[row,col], iiXpositions[col] + 46, iiYpositions[row] + 36)
			iuSquares[row, col] = luSquares_dw[row, col]
		end if
		luSquare = iuSquares[row,col]
		luSquare.uf_initialize(iiRowsCols, this)
		luSquare.TabOrder = (row - 1) * iiRowsCols + col
		luSquare.iiRow = row
		luSquare.iiCol   = col
		// make the columns and boxes arrays for easier access in other functions
		iuColumns[col, row] = luSquare
		wf_rowcol_to_box(row, col, REF boxNum, REF boxPos)
		iuBoxes[boxNum, boxPos] = luSquare
		luSquare.iiBox = boxNum
		// set the alternating box colours
		luSquare.uf_reset_color()
	next
next

// set the tab order of the buttons to be after all of the squares we have inserted
cb_start.TabOrder = 100
cb_solve.TabOrder = 101
cb_step.TabOrder = 102
cb_save.TabOrder = 103
cb_load.TabOrder = 104
cb_clear.TabOrder = 105
cb_help.TabOrder = 106
cb_switch.TabOrder = 107
cb_options.TabOrder = 108

end subroutine

private function boolean wf_is_puzzle_clear ();// Return TRUE if no squares of the puzzle have anything in them (it's "clear"), FALSE otherwise.

int row, col

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		if iuSquares[row, col].ibResultVisible then return FALSE
	next
next

return TRUE
end function

private subroutine wf_clear_all ();// Clear everything in the puzzle, and set it back to its starting view, without checking whether there's anything in it
// or prompting first about clearing.

int row, col

this.SetRedraw(FALSE)
for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		iuSquares[row, col].uf_clear_all()
	next
next
this.SetRedraw(TRUE)

wf_reset_backcolors()
iiClickedRow = 0
iiClickedCol = 0

cb_solve.Enabled = FALSE
cb_step.Enabled = FALSE

ibStarted = FALSE
ibStepping = FALSE

ilPausesDuration = 0

end subroutine

public subroutine wf_copilot_alt_solution ();/*
Alright Dan — here’s the **full PowerScript Sudoku solver rewritten to use decimal bitmasks**, fully optimized for PowerBuilder’s 1‑based arrays and 32‑bit `long` type.

This version avoids scanning rows/columns/boxes and instead uses constant‑time mask checks. It’s significantly faster than the loop‑based version.

---

# ✅ **PowerScript Sudoku Solver Using Decimal Bitmasks**

### Data structures
You need three mask arrays:

```powerscript
long rowMask[9]
long colMask[9]
long boxMask[9]
```

Each mask is a 9‑digit decimal number where each digit is either:

- `0` → digit not used  
- `1` → digit used  

Example:  
`001010001` means digits 3, 6, and 9 are used.

---

# 📌 **Helper: Get Box Index (1–9)**

```powerscript
integer function get_box (integer row, integer col)
    return ((row - 1) / 3) * 3 + ((col - 1) / 3) + 1
end function
```

---

# 📌 **Helper: Check if digit is allowed**

```powerscript
boolean function is_allowed (long mask, integer digit)
    long bit = Long(10 ^ (digit - 1))
    return ((mask / bit) mod 10) = 0
end function
```

---

# 📌 **Helper: Set digit in mask**

```powerscript
long function set_digit (long mask, integer digit)
    return mask + Long(10 ^ (digit - 1))
end function
```

---

# 📌 **Helper: Clear digit in mask**

```powerscript
long function clear_digit (long mask, integer digit)
    return mask - Long(10 ^ (digit - 1))
end function
```

---

# 📌 **Initialize masks from the starting board**

```powerscript
subroutine init_masks (integer board[9,9], &
                       long rowMask[9], &
                       long colMask[9], &
                       long boxMask[9])

    integer r, c, d, b

    for r = 1 to 9
        rowMask[r] = 0
        colMask[r] = 0
        boxMask[r] = 0
    next

    for r = 1 to 9
        for c = 1 to 9
            d = board[r,c]
            if d > 0 then
                b = get_box(r,c)
                rowMask[r] = set_digit(rowMask[r], d)
                colMask[c] = set_digit(colMask[c], d)
                boxMask[b] = set_digit(boxMask[b], d)
            end if
        next
    next
end subroutine
```

---

# 📌 **Find next empty cell**

```powerscript
boolean function find_empty (integer board[9,9], &
                             ref integer row, &
                             ref integer col)

    integer r, c
    for r = 1 to 9
        for c = 1 to 9
            if board[r,c] = 0 then
                row = r
                col = c
                return TRUE
            end if
        next
    next

    return FALSE
end function
```

---

# 🚀 **Main Solver Using Bitmasks**

```powerscript
boolean function solve_sudoku (integer board[9,9], &
                               long rowMask[9], &
                               long colMask[9], &
                               long boxMask[9])

    integer row, col
    if not find_empty(board, row, col) then
        return TRUE   // solved
    end if

    integer digit
    integer box = get_box(row, col)

    for digit = 1 to 9

        if is_allowed(rowMask[row], digit) and &
           is_allowed(colMask[col], digit) and &
           is_allowed(boxMask[box], digit) then

            // Place digit
            board[row,col] = digit
            rowMask[row] = set_digit(rowMask[row], digit)
            colMask[col] = set_digit(colMask[col], digit)
            boxMask[box] = set_digit(boxMask[box], digit)

            if solve_sudoku(board, rowMask, colMask, boxMask) then
                return TRUE
            end if

            // Undo
            board[row,col] = 0
            rowMask[row] = clear_digit(rowMask[row], digit)
            colMask[col] = clear_digit(colMask[col], digit)
            boxMask[box] = clear_digit(boxMask[box], digit)

        end if

    next

    return FALSE
end function
```

---

# 🎉 **Usage Example**

```powerscript
integer board[9,9]
long rowMask[9], colMask[9], boxMask[9]

// Fill board[...] with your puzzle (0 = empty)

init_masks(board, rowMask, colMask, boxMask)

if solve_sudoku(board, rowMask, colMask, boxMask) then
    MessageBox("Sudoku", "Solved")
else
    MessageBox("Sudoku", "No solution")
end if
```

---

# 🧠 Performance Notes

This version is **much faster** than the loop‑based version because:

- Checking validity is constant‑time  
- No scanning rows/columns/boxes  
- Masks update instantly  
- Backtracking becomes dramatically more efficient  

On typical puzzles, this runs **3–10× faster** in PowerScript.

---

If you want, I can also give you:

- a version that chooses the cell with the *fewest possible candidates* (huge speed boost)  
- a DataWindow‑based UI solver  
- or a version that prints candidate sets for debugging  

Just tell me what you want next.
*/
end subroutine

on w_sudoku_base.create
this.cb_options=create cb_options
this.cb_switch=create cb_switch
this.cb_step=create cb_step
this.cb_help=create cb_help
this.cb_clear=create cb_clear
this.cb_load=create cb_load
this.cb_save=create cb_save
this.cb_solve=create cb_solve
this.cb_start=create cb_start
this.r_1=create r_1
this.ln_vert_thin_1=create ln_vert_thin_1
this.ln_vert_thin_2=create ln_vert_thin_2
this.ln_vert_thin_3=create ln_vert_thin_3
this.ln_vert_thin_4=create ln_vert_thin_4
this.ln_vert_thin_5=create ln_vert_thin_5
this.ln_vert_thin_6=create ln_vert_thin_6
this.ln_vert_thick_1=create ln_vert_thick_1
this.ln_vert_thick_2=create ln_vert_thick_2
this.ln_horiz_thin_1=create ln_horiz_thin_1
this.ln_horiz_thin_2=create ln_horiz_thin_2
this.ln_horiz_thick_1=create ln_horiz_thick_1
this.ln_horiz_thin_3=create ln_horiz_thin_3
this.ln_horiz_thin_4=create ln_horiz_thin_4
this.ln_horiz_thick_2=create ln_horiz_thick_2
this.ln_horiz_thin_5=create ln_horiz_thin_5
this.ln_horiz_thin_6=create ln_horiz_thin_6
this.Control[]={this.cb_options,&
this.cb_switch,&
this.cb_step,&
this.cb_help,&
this.cb_clear,&
this.cb_load,&
this.cb_save,&
this.cb_solve,&
this.cb_start,&
this.r_1,&
this.ln_vert_thin_1,&
this.ln_vert_thin_2,&
this.ln_vert_thin_3,&
this.ln_vert_thin_4,&
this.ln_vert_thin_5,&
this.ln_vert_thin_6,&
this.ln_vert_thick_1,&
this.ln_vert_thick_2,&
this.ln_horiz_thin_1,&
this.ln_horiz_thin_2,&
this.ln_horiz_thick_1,&
this.ln_horiz_thin_3,&
this.ln_horiz_thin_4,&
this.ln_horiz_thick_2,&
this.ln_horiz_thin_5,&
this.ln_horiz_thin_6}
end on

on w_sudoku_base.destroy
destroy(this.cb_options)
destroy(this.cb_switch)
destroy(this.cb_step)
destroy(this.cb_help)
destroy(this.cb_clear)
destroy(this.cb_load)
destroy(this.cb_save)
destroy(this.cb_solve)
destroy(this.cb_start)
destroy(this.r_1)
destroy(this.ln_vert_thin_1)
destroy(this.ln_vert_thin_2)
destroy(this.ln_vert_thin_3)
destroy(this.ln_vert_thin_4)
destroy(this.ln_vert_thin_5)
destroy(this.ln_vert_thin_6)
destroy(this.ln_vert_thick_1)
destroy(this.ln_vert_thick_2)
destroy(this.ln_horiz_thin_1)
destroy(this.ln_horiz_thin_2)
destroy(this.ln_horiz_thick_1)
destroy(this.ln_horiz_thin_3)
destroy(this.ln_horiz_thin_4)
destroy(this.ln_horiz_thick_2)
destroy(this.ln_horiz_thin_5)
destroy(this.ln_horiz_thin_6)
end on

event key;// Catch digits being typed to put them into a square. Do it here, and pass it through to the square, because
// the square is not catching key events

if iiClickedRow = 0 or iiClickedCol = 0 then return // no action if no square is selected!

if wf_handle_navigation_keys(key, keyflags) then return

if keyFlags <> 0 then return

String lsKey
u_square_base lSquare
boolean lbIsOriginal

lSquare = iuSquares[iiClickedRow, iiClickedCol]

// Can't change original values once started
if ibStarted and lSquare.ibResultVisible and lSquare.ibIsOriginal then
	Beep(1)
	return
end if

Choose Case key
	Case Key1!
		lsKey = "1"
	Case Key2!
		lsKey = "2"
	Case Key3!
		lsKey = "3"
	Case Key4!
		lsKey = "4"
	Case Key5!
		lsKey = "5"
	Case Key6!
		lsKey = "6"
	Case Key7!
		if iiRowsCols = 9 then lsKey = "7"
	Case Key8!
		if iiRowsCols = 9 then lsKey = "8"
	Case Key9!
		if iiRowsCols = 9 then lsKey = "9"
	Case KeyBack!, KeyDelete!
		lsKey = " "
End Choose

if lsKey > "" then
	if lsKey = " " then lsKey = ""
	if wf_check_allowed_result(iiClickedRow, iiClickedCol, lsKey, VERBOSE) then
		lSquare.uf_set_result(lsKey, NOT (ibStarted or lSquare.ibDigitsVisible))
		if wf_is_puzzle_solved() then
			MessageBox("Sudoku", "You have solved the puzzle!")
		end if
	end if
end if

end event

event open;// This has been replaced by the Open even in inheritors, which set iiRowsCols and then call wf_open().
end event

type cb_step from commandbutton within w_sudoku_base
integer x = 681
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 30
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
boolean enabled = false
string text = "S&tep"
end type

event clicked;// Follow a bunch of steps to solve the puzzle, stopping after each step to tell what was done and give an option to stop

ibStepping = TRUE

wf_full_solve()

end event

type cb_help from commandbutton within w_sudoku_base
integer x = 2235
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 70
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "&Help"
end type

event clicked;// Open the PDF help file

String lsFile

lsFile = gsCurrentDirectory + "\Sudoku.pdf"

if Not FileExists(lsFile) then
	MessageBox("Sudoku", "Sorry, the Help file " + lsFile + " was not found in the program's directory.")
	return
end if

// According to some sources, Run(lsFile) should open it, but it seems to do nothing.
Long ll_return
string ls_null
long ll_null

SetNull(ls_null)
SetNull(ll_null)

ll_return = ShellExecute(ll_null, "open", lsFile, ls_null, ls_null, 1) // 1 means show the window

end event

type cb_clear from commandbutton within w_sudoku_base
integer x = 1851
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 60
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "&Clear"
end type

event clicked;// Clear the whole puzzle back to nothing in it and no selected square

// confirm first, if any squares have results
if NOT wf_is_puzzle_clear() then
	if MessageBox("Sudoku", "There are already results in the puzzle. Are you sure you want to clear it?", &
								Question!, YesNo!) <> 1 then
		return
	end if
end if

wf_clear_all()

end event

type cb_load from commandbutton within w_sudoku_base
integer x = 1330
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 50
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "&Load"
end type

event clicked;// Load a previously-saved set of results, saved by cb_load.Clicked.
// The results in iiRowsCols rows of a user-selected text file, surrounded by border and separator rows.
// Each row is iiRowsCols consecutive results from the squares in that row of the puzzle, returned from uf_save_value(),
//    with vertical bar separators before the first one, and after each one.
// The square value is three spaces if it doesn't have a result digit in it,
// or the result digit 3 times, if it's bold (an original puzzle digit), or the result digit surrounded by two spaces if not.

int row, col, liFile, liPos, liLineLen, liCells
long llRet
ulong lFlag
string s, lsCurrentDir, lsPathName, lsFileName, lsInitDir, lsLine, lsDigit
boolean lbIsOriginal, lbFirst = TRUE

// first make sure we select a file, defaulting to a previously-saved one
if isSaveFile > "" then
	lsPathName = isSaveFile
	liPos = LastPos(isSaveFile, "\")
	lsFileName = Mid(isSaveFile, liPos + 1)
	lsInitDir = Left(isSaveFile, liPos - 1)
else
	lsInitDir = gsCurrentDirectory
	lsPathName = lsInitDir
	// lsFileName = "save.sud"
end if
lFlag = 2 ^ (OFN_EXPLORER - 1) + 2 ^ (OFN_NOCHANGEDIR - 1) + 2 ^ (OFN_FILEMUSTEXIST - 1)

if GetFileOpenName("Load File Name", REF lsPathName, REF lsFileName, "sud", "Sudoku files (*.sud),*.sud", &
									  lsInitDir, lFlag) <> 1 then 
	return
end if

// Check we can clear the puzzle
if NOT wf_is_puzzle_clear() then
	if MessageBox("Sudoku", "Is it OK to whatever is currently displayed, before Loading a puzzle?", Question!, YesNo!) <> 1 then
		return
	end if
end if

wf_clear_all()

liFile = FileOpen(lsPathName, LineMode!, Read!, Shared!, Replace!, EncodingAnsi!)
if liFile = -1 then 
	MessageBox("Sudoku", "Cannot open file " + lsPathName + ": " + wf_get_last_error_message())
	return
end if

// Read the lines
for row = 1 to iiRowsCols
	llRet = FileReadEx(liFile, REF lsLine) // skip top or separator line
	llRet = FileReadEx(liFile, REF lsLine)
	if llRet < 0 then
		MessageBox("Sudoku", "Error " + String(llRet) + " reading from file " + lsPathName + ": " + wf_get_last_error_message())
		FileClose(liFile)
		return
	end if
	
	// Check it is for the right size puzzle - line lengths seem to be either 4 x iiRowsCols, or one higher
	if lbFirst then
		lbFirst = FALSE
		liLineLen = Len(lsLine)
		if Mod(liLineLen, 2) = 1 then liLineLen --
		liCells = liLineLen / 4
		if liCells <> iiRowsCols then
			MessageBox("Sudoku", "This appears to be a file saved from a " + String(liCells) + "x" + String(liCells) + &
														 " Sudoku, rather than a " + String(iiRowsCols) + "x" + String(iiRowsCols) + " one.~n~n" + &
														 "It cannot be loaded into this puzzle", Exclamation!)
			FileClose(liFile)
			return
		end if
	end if
	
	// parse the line and fill in the results
	for col = 1 to iiRowsCols
		s = Mid(lsLine, col * 4 - 2, 3)
		lsDigit = Mid(s, 2, 1) 
		if lsDigit = " " then CONTINUE // nothing in this square
		lbIsOriginal = Left(s, 1) <> " "
		iuSquares[row, col].uf_set_result(lsDigit, lbIsOriginal)
	next
next

FileClose(liFile)

// save for re-loads or re-saves, after successful save
isSaveFile = lsPathName

end event

type cb_save from commandbutton within w_sudoku_base
integer x = 1024
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 40
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "S&ave"
end type

event clicked;// Save the currently selected results, in iiRowsCols rows of a user-selected text file, surrounded by border and separator rows.
// Each row is iiRowsCols consecutive results from the squares in that row of the puzzle, returned from uf_save_value(),
//    with vertical bar separators before the first one, and after each one.
// The square value is three spaces if it doesn't have a result digit in it,
// or the result digit 3 times, if it's bold (an original puzzle digit), or the result digit surrounded by two spaces if not.

int row, col, liFile, liPos
long llRet
ulong lFlag
string s, lsCurrentDir, lsPathName, lsFileName, lsInitDir

// borders and separator using simple box-drawing characters
string lsBorderLine
string lsVertical = "|"

lsBorderLine = "+" + Fill("---+", 4 * iiRowsCols)

// first make sure we can get the file
if isSaveFile > "" then
	lsPathName = isSaveFile
	liPos = LastPos(isSaveFile, "\")
	lsFileName = Mid(isSaveFile, liPos + 1)
	lsInitDir = Left(isSaveFile, liPos - 1)
else
	lsInitDir = gsCurrentDirectory
	lsPathName = lsInitDir + "\save.sud"
	lsFileName = "save.sud"
end if
lFlag = 2 ^ (OFN_EXPLORER - 1) + 2 ^ (OFN_NOCHANGEDIR - 1) + 2 ^ (OFN_OVERWRITEPROMPT - 1)

if GetFileSaveName("Save File Name", REF lsPathName, REF lsFileName, "sud", "Sudoku files (*.sud),*.sud", &
									  lsInitDir, lFlag) <> 1 then 
	return
end if

// build the output
for row = 1 to iiRowsCols
	s += lsBorderLine + "~n"
	for col = 1 to iiRowsCols
		s += lsVertical + iuSquares[row, col].uf_save_value()
	next
	s += lsVertical + "~n"
next
s += lsBorderLine + "~n"

liFile = FileOpen(lsPathName, TextMode!, Write!, LockWrite!, Replace!, EncodingAnsi!)
if liFile = -1 then 
	MessageBox("Sudoku", "Cannot open file " + lsPathName + ": " + wf_get_last_error_message())
	return
end if

llRet = FileWriteEx(liFile, s)
FileClose(liFile)

if llRet < 0 then
	MessageBox("Sudoku", "Error " + String(llRet) + " writing to file " + lsPathName + ": " + wf_get_last_error_message())
	return
end if

// save for re-loads or re-saves, after successful save
isSaveFile = lsPathName

end event

type cb_solve from commandbutton within w_sudoku_base
integer x = 366
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 20
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
boolean enabled = false
string text = "S&olve"
end type

event clicked;// Follow a bunch of steps to solve the puzzle

ibStepping = FALSE

wf_full_solve()

end event

type cb_start from commandbutton within w_sudoku_base
integer x = 50
integer y = 1864
integer width = 265
integer height = 112
integer taborder = 10
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "&Start"
end type

event clicked;// show the 1-iiRowsCols digits in all squares that don't have a result digit in them or already have the 1-iiRowsCols digits in them

int row, col
u_square_base lSquare

wf_set_redraw_all(FALSE)

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		lSquare = iuSquares[row, col]
		if NOT (lSquare.ibResultVisible OR lSquare.ibDigitsVisible) then
			lSquare.uf_show_digits()
		end if
	next
next

wf_prepare_for_solve() // re-bubble all of the results

wf_set_redraw_all(TRUE)

cb_solve.Enabled = TRUE
cb_step.Enabled = TRUE

ibStarted = TRUE

end event

type r_1 from rectangle within w_sudoku_base
long linecolor = 33554432
integer linethickness = 6
long fillcolor = 1073741824
integer x = 46
integer y = 36
integer width = 2455
integer height = 1788
end type

type ln_vert_thin_1 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 320
integer beginy = 36
integer endx = 320
integer endy = 1824
end type

type ln_vert_thin_2 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 590
integer beginy = 36
integer endx = 590
integer endy = 1824
end type

type ln_vert_thin_3 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 1134
integer beginy = 36
integer endx = 1134
integer endy = 1824
end type

type ln_vert_thin_4 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 1403
integer beginy = 36
integer endx = 1403
integer endy = 1824
end type

type ln_vert_thin_5 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 1952
integer beginy = 36
integer endx = 1952
integer endy = 1824
end type

type ln_vert_thin_6 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 2222
integer beginy = 36
integer endx = 2222
integer endy = 1824
end type

type ln_vert_thick_1 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 6
integer beginx = 864
integer beginy = 36
integer endx = 864
integer endy = 1820
end type

type ln_vert_thick_2 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 7
integer beginx = 1682
integer beginy = 36
integer endx = 1682
integer endy = 1820
end type

type ln_horiz_thin_1 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 46
integer beginy = 236
integer endx = 2501
integer endy = 236
end type

type ln_horiz_thin_2 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 46
integer beginy = 436
integer endx = 2501
integer endy = 436
end type

type ln_horiz_thick_1 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 6
integer beginx = 46
integer beginy = 636
integer endx = 2496
integer endy = 636
end type

type ln_horiz_thin_3 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 46
integer beginy = 832
integer endx = 2501
integer endy = 832
end type

type ln_horiz_thin_4 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 46
integer beginy = 1028
integer endx = 2501
integer endy = 1028
end type

type ln_horiz_thick_2 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 7
integer beginx = 46
integer beginy = 1228
integer endx = 2496
integer endy = 1228
end type

type ln_horiz_thin_5 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 46
integer beginy = 1424
integer endx = 2501
integer endy = 1424
end type

type ln_horiz_thin_6 from line within w_sudoku_base
long linecolor = 33554432
integer linethickness = 4
integer beginx = 46
integer beginy = 1620
integer endx = 2501
integer endy = 1620
end type

type cb_switch from commandbutton within w_sudoku_base
integer x = 50
integer y = 2024
integer width = 658
integer height = 112
integer taborder = 10
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "S&witch to 6x6 Sudoku"
end type

event clicked;// Switch to the other size of sudoku (after confirmation, if the puzzle isn't empty)

if NOT wf_is_puzzle_clear() then
	if MessageBox("Sudoku", "There are already results in the puzzle. Are you sure you want to switch to the other size?", &
								Question!, YesNo!) <> 1 then
		return
	end if
end if

gbSwitch = TRUE
Close(Parent)

end event

type cb_options from commandbutton within w_sudoku_base
integer x = 1024
integer y = 2024
integer width = 293
integer height = 112
integer taborder = 40
integer textsize = -10
integer weight = 400
fontcharset fontcharset = ansi!
fontpitch fontpitch = variable!
fontfamily fontfamily = swiss!
string facename = "Tahoma"
string text = "O&ptions"
end type

event clicked;Open(w_options)
end event

