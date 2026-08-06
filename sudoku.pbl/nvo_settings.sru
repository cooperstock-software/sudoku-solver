forward
global type nvo_settings from nonvisualobject
end type
end forward

global type nvo_settings from nonvisualobject autoinstantiate
end type

type variables
string isIniFile
end variables

forward prototypes
public subroutine uf_write_string (string askey, string asvalue)
public subroutine uf_write_boolean (string askey, boolean abvalue)
public function string uf_read_string (string askey, string asdefault)
public function boolean uf_read_boolean (string askey, boolean abdefault)
public function boolean uf_check_file_exists ()
public subroutine uf_write_int (string askey, integer aivalue)
public function integer uf_read_int (string askey, integer aidefault)
end prototypes

public subroutine uf_write_string (string askey, string asvalue);// Write asValue to the key asKey in our INI file

if NOT uf_check_file_exists() then return

SetProfileString(isIniFile, "All", asKey, asValue)
end subroutine

public subroutine uf_write_boolean (string askey, boolean abvalue);// Write abValue (as "Y" or "N") to the key asKey in our INI file

string lsValue = "N"

if abValue then lsValue = "Y"

uf_write_string(asKey, lsValue)

end subroutine

public function string uf_read_string (string askey, string asdefault);// Read and return the value in the key asKey in our INI file. Return asDefault if not found

if NOT uf_check_file_exists() then return asDefault

return ProfileString(isIniFile, "All", asKey, asDefault)
end function

public function boolean uf_read_boolean (string askey, boolean abdefault);// Read and return the boolean value (stored as "Y" or "N") in the key asKey in our INI file. Return abDefault if not found.

if NOT uf_check_file_exists() then return abDefault

string lsDefault = "N"
string lsValue

if abDefault then lsDefault = "Y"

lsValue = ProfileString(isIniFile, "All", asKey, lsDefault)

if lsValue = "Y" then return TRUE
return FALSE

end function

public function boolean uf_check_file_exists ();// Check that our profile file exists, if not, create it.
// Return TRUE unless it didn't exist and could not be created.

String lsFile
int liFile

isIniFile = gsCurrentDirectory + "\sudoku.ini"

if NOT FileExists(isIniFile) then
	liFile = FileOpen(isIniFile, LineMode!, Write!, Shared!, Replace!, EncodingAnsi!)
	if liFile <= 0 then
		MessageBox("Sudoku", "Cannot create file " + isIniFile + " for storing Options.")
		return FALSE
	end if
	if FileWrite(liFile, "[All]") <= 0 then
		FileClose(liFile)
		MessageBox("Sudoku", "Cannot write to file " + isIniFile + " for storing Options.")
		return FALSE
	end if
	FileClose(liFile)
end if

return TRUE

	
end function

public subroutine uf_write_int (string askey, integer aivalue);// Write aiValue to the key asKey in our INI file

uf_write_string(asKey, String(aiValue))

end subroutine

public function integer uf_read_int (string askey, integer aidefault);// Read and return the integer value in the key asKey in our INI file. Return aiDefault if not found

if NOT uf_check_file_exists() then return aiDefault

return ProfileInt(isIniFile, "All", asKey, aiDefault)
end function

on nvo_settings.create
call super::create
TriggerEvent( this, "constructor" )
end on

on nvo_settings.destroy
TriggerEvent( this, "destructor" )
call super::destroy
end on

