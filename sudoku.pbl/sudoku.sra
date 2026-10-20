//objectcomments Generated Application Object
forward
global type sudoku from application
end type
global transaction sqlca
global dynamicdescriptionarea sqlda
global dynamicstagingarea sqlsa
global error error
global message message
end forward

global variables
constant boolean VERBOSE = TRUE
constant boolean SILENT = FALSE

// values for abIsOriginal arg to a couple of u_square functions
constant boolean ORIGINAL = TRUE
constant boolean SOLVED = FALSE

// values for abIsPossible arg to a u_square function
constant boolean POSSIBLE = TRUE
constant boolean IMPOSSIBLE = FALSE

boolean gbSwitch // Are we in the process of switching sizes between 9x9 and 6x6 or vice versa

nvo_settings gnv_settings

string gsCurrentDirectory
boolean gbDoSleeps // do we sleep after each solved (or proposed) digit?
boolean gbReportDuration // do we report the # of seconds taken for a solve?
boolean gbShowSmallDigits // do we show the small digits, or not?
boolean gbUseC // use C code for backtracking solution rather than PB?
boolean gbShowAttempts // in backtracking PB code, show digits being considered
boolean gbDebug // are we in debug mode

constant int SIMPLE_PROMPT_BACKTRACK = 1
constant int SIMPLE_AUTO_BACKTRACK = 2
constant int ONLY_BACKTRACK = 3

int giMethod

end variables

global type sudoku from application
string appname = "sudoku"

string themepath = "C:\Program Files (x86)\Appeon\PowerBuilder 25.0\IDE\theme"
string themename = "Do Not Use Themes"
boolean nativepdfvalid = false
boolean nativepdfincludecustomfont = false
string nativepdfappname = ""
long richtextedittype = 5
long richtexteditx64type = 5
long richtexteditversion = 3
string richtexteditkey = ""
string appicon = ""
string appruntimeversion = "25.0.0.3711"
boolean manualsession = false
boolean unsupportedapierror = false
boolean ultrafast = false
boolean bignoreservercertificate = false
uint ignoreservercertificate = 0
long webview2distribution = 0
boolean webview2checkx86 = false
boolean webview2checkx64 = false
string webview2url = "https://developer.microsoft.com/en-us/microsoft-edge/webview2/"
end type
global sudoku sudoku

type variables

end variables

on sudoku.create
appname="sudoku"
message=create message
sqlca=create transaction
sqlda=create dynamicdescriptionarea
sqlsa=create dynamicstagingarea
error=create error
end on

on sudoku.destroy
destroy(sqlca)
destroy(sqlda)
destroy(sqlsa)
destroy(error)
destroy(message)
end on

event open;int liRowsCols = 9

gsCurrentDirectory = GetCurrentDirectory()

gbDoSleeps = gnv_settings.uf_read_boolean("DoSleeps", TRUE)
gbReportDuration = gnv_settings.uf_read_boolean("ReportDuration", FALSE)
giMethod = gnv_settings.uf_read_int("Method", SIMPLE_PROMPT_BACKTRACK)
gbShowSmallDigits = gnv_settings.uf_read_boolean("ShowSmallDigits", TRUE)
gbUseC = gnv_settings.uf_read_boolean("UseC", FALSE)
gbShowAttempts = gnv_settings.uf_read_boolean("ShowAttempts", FALSE)
gbDebug = gnv_settings.uf_read_boolean("Debug", FALSE)

do while TRUE
	if liRowsCols = 9 then
		Open(w_sudoku_9)
	else
		Open(w_sudoku_6)
	end if
	if NOT gbSwitch then EXIT
	gbSwitch = FALSE
	if liRowsCols = 9 then
		liRowsCols = 6
	else
		liRowsCols = 9
	end if
loop
end event

