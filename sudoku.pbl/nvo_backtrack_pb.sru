forward
global type nvo_backtrack_pb from nvo_backtrack_base
end type
end forward

global type nvo_backtrack_pb from nvo_backtrack_base
end type
global nvo_backtrack_pb nvo_backtrack_pb

type variables
/* Used in new backtracking method:
 * ilRowMasks[i] is a 9-digit number, with information about row number i, with the j-th right-most digit being either
 *   a 0 (if the digit j doesn't already appear in that row) or a 1 (if the digit j does already appear in that row).
 *   So the 1's place is for digit 1, the 10's place for digit 2, etc.
 * Similarly, ilColMasks[i] refers to column number i, and ilBoxMasks[i] refers to box number i.
 * These values can be:
 *    tested with uf_is_allowed(long maskValue, int digit), which returns true if the appropriate digit is a 0, 
 *    set to mark them as being already present with uf_set_digit(long maskValue, int digit), or
 *    cleared to mark them as not already present with uf_clear_digit(long maskValue, int digit).
 * "bt" stands for BackTrack!
 */
long ilRowMasks[9]
long ilColMasks[9]
long ilBoxMasks[9]

end variables

forward prototypes
private function boolean uf_is_allowed (long mask, integer digit)
private function long uf_set_digit (long mask, integer digit)
private function long uf_clear_digit (long mask, integer digit)
public subroutine uf_setup_board (ref integer board[9, 9])
public subroutine uf_init_masks (readonly integer board[9, 9], ref long alrowmasks[9], ref long alcolmasks[9], ref long alboxmasks[9])
private function boolean uf_find_empty (readonly integer board[9, 9], ref integer foundrow, ref integer foundcol)
private function boolean uf_solve_sudoku (ref integer board[9, 9], ref long alrowmasks[9], ref long alcolmasks[9], ref long alboxmasks[9])
private subroutine uf_transfer_back (readonly integer board[9, 9])
public function boolean uf_do_all ()
end prototypes

private function boolean uf_is_allowed (long mask, integer digit);// New Backtracking Helper Method: 
// Return whether the digit is allowed in the row, col or box mask value (it's not currently present in that row, col or box).

long divisor

divisor = Long(10 ^ (digit - 1))
return Mod(Long(mask / divisor), 10) = 0
end function

private function long uf_set_digit (long mask, integer digit);// New Backtracking Helper Method: 
// Return new version of mask, with the digit set in it. This assumes the digit is not already set in it!
// Setting the digit indicates that the digit is already present in the row, column or box the mask represents.

return mask + Long(10 ^ (digit - 1))
end function

private function long uf_clear_digit (long mask, integer digit);// New Backtracking Helper Method: 
// Return new version of mask, with the digit cleared from it. This assumes the digit is currently set in it!
// Clearing the digit indicates that the digit is not already present in the row, column or box the mask represents.

return mask - Long(10 ^ (digit - 1))
end function

public subroutine uf_setup_board (ref integer board[9, 9]);// New Backtracking Helper Method: 
// Set up the initial Board array of current values, 0 for no value.

int row, col
u_square_base lSquare
string s

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		board[row, col] = 0
		lSquare = iuSquares[row, col]
		if lSquare.ibResultVisible then
			s = lSquare.uf_result_text()
			if s > "" then
				board[row, col] = Integer(s)
			end if
		end if
	next
next
end subroutine

public subroutine uf_init_masks (readonly integer board[9, 9], ref long alrowmasks[9], ref long alcolmasks[9], ref long alboxmasks[9]);// New Backtracking Helper:
// Initialize masks from the starting board

integer row, col, digit, box

for row = 1 to iiRowsCols
     alRowMasks[row] = 0
     alColMasks[row] = 0
     alBoxMasks[row] = 0
 next

 for row = 1 to iiRowsCols
     for col = 1 to iiRowsCols
         digit = board[row,col]
         if digit > 0 then
             box = iuSquares[row,col].iiBox
             alRowMasks[row] = uf_set_digit(alRowMasks[row], digit)
             alColMasks[col] = uf_set_digit(alColMasks[col], digit)
             alBoxMasks[box] = uf_set_digit(alBoxMasks[box], digit)
         end if
     next
 next

end subroutine

private function boolean uf_find_empty (readonly integer board[9, 9], ref integer foundrow, ref integer foundcol);// New Backtracking Helper:
// Find next empty cell and fill it into foundRow and foundCol. 
// Return TRUE if there is one, FALSE if not.

integer row, col

for row = 1 to iiRowsCols
  for col = 1 to iiRowsCols
      if board[row,col] = 0 then
          foundRow = row
          foundCol = col
          return TRUE
      end if
  next
next

return FALSE
end function

private function boolean uf_solve_sudoku (ref integer board[9, 9], ref long alrowmasks[9], ref long alcolmasks[9], ref long alboxmasks[9]);// Main new backtracking solving function - recursive!
// Return TRUE for success, FALSE for failure.

integer row, col

if not uf_find_empty(board, REF row, REF col) then
  return TRUE   // solved
end if

integer digit, box
u_square_base lSquare

lSquare = iuSquares[row,col]
box = lSquare.iiBox

for digit = 1 to iiRowsCols

  if uf_is_allowed(alRowMasks[row], digit) and &
     uf_is_allowed(alColMasks[col], digit) and &
     uf_is_allowed(alBoxMasks[box], digit) then

      // Place digit
      board[row,col] = digit
		// Can take up to 10 times longer if we include the uf_set_result calls here!
		if gbShowAttempts then
			lSquare.uf_set_result(String(digit), SOLVED)
		end if
		
      alRowMasks[row] = uf_set_digit(alRowMasks[row], digit)
      alColMasks[col] = uf_set_digit(alColMasks[col], digit)
      alBoxMasks[box] = uf_set_digit(alBoxMasks[box], digit)

      if uf_solve_sudoku(REF board, REF alRowMasks, REF alColMasks, REF alBoxMasks) then
          return TRUE
      end if

      // Undo
      board[row,col] = 0
		if gbShowAttempts then
			lSquare.uf_set_result("", SOLVED)
		end if
      alRowMasks[row] = uf_clear_digit(alRowMasks[row], digit)
      alColMasks[col] = uf_clear_digit(alColMasks[col], digit)
      alBoxMasks[box] = uf_clear_digit(alBoxMasks[box], digit)

  end if

next

return FALSE

end function

private subroutine uf_transfer_back (readonly integer board[9, 9]);// New Backtracking Function:
// Transfer results back to our UI from the solved board.

int row, col
u_square_base lSquare

for row = 1 to iiRowsCols
	for col = 1 to iiRowsCols
		lSquare = iuSquares[row, col]
		if NOT lSquare.ibResultVisible then
			lSquare.uf_set_result(String(board[row, col]), SOLVED)
		end if
	next
next

end subroutine

public function boolean uf_do_all ();// Set up and do the backtracking, and put the results back into the board.
// Return TRUE for complete, FALSE (and a message) for failure.

int board[9,9]

uf_setup_board(REF board)
uf_init_masks(board, REF ilRowMasks, REF ilColMasks, REF ilBoxMasks)

if NOT uf_solve_sudoku(REF board, REF ilRowMasks, REF ilColMasks, REF ilBoxMasks) then
	MessageBox("Sudoku", "The possibly slower method was not successful.")
	return FALSE
else
	// transfer the results back to the puzzle
	uf_transfer_back(board)
	return TRUE
end if
end function

on nvo_backtrack_pb.create
call super::create
end on

on nvo_backtrack_pb.destroy
call super::destroy
end on

event constructor;call super::constructor;// This version uses pure PowerBuilder code


end event

