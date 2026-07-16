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

boolean gbSwitch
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

