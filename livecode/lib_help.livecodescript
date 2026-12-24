script "lib_help"
######################################################################################
## lib_help (LIB_HELP): a small wiki in a floating window, for any program's Help menu
##
##   start using stack ".../LIB_HELP/livecode/lib_help.livecodescript"
##   Help.Open "BitEditor", ".../LIB_BIT/editor/help/topics.txt"                 the index and the first page
##   Help.Open "BitEditor", ".../LIB_BIT/editor/help/topics.txt", "Open Pack"    that page
##   put Help.Problems(".../topics.txt")                                         links that lead nowhere, and so on
##
## The window "Help <program>": left an index (every page, A to Z) with a Find box over it that
## looks in the titles, the search words and the text; right the page, its links, and Back.
##
## THE FILE is plain text (UTF-8), one page after another:
##   = Open Pack                         the page's title, unique in the file
##   words: cellpack, level, rooms       more words to find it by (optional)
##   menu: File > Open Pack...           the menu words it explains, one line each (optional)
##   see: New Pack; Pack Window          the links under the page (optional)
##                                       an empty line, then the text
##   A line is a paragraph. A line that starts with "- " is a point of a list.
##   [[Pack Window]] is a link to that page, [[Pack Window|the list of maps]] one with other words.
##   Lines before the first "= " are notes for whoever writes the file.
## A program's help file stays with the program; LIB_HELP/catalog.tsv says where each one is.
######################################################################################

constant kW = 660
constant kH = 470

local sBook              -- [program]["file" "title" "words" "menu" "see" "text" "order" "now" "back" "shown"]

-------------------------------------------------------------------- the file

-- a help file as an array: ["order"] = the titles in the file's order, and by title ["words"], ["menu"], ["see"], ["text"]
function Help.Read pFile
   local tAll, tLine, tTitle, tBook, tHead
   put textDecode(URL ("binfile:" & pFile), "UTF-8") into tAll
   replace numToChar(13) & numToChar(10) with numToChar(10) in tAll
   replace numToChar(13) with numToChar(10) in tAll
   put false into tHead
   repeat for each line tLine in tAll
      if char 1 to 2 of tLine is "= " then
         put word 1 to -1 of (char 3 to -1 of tLine) into tTitle
         put tTitle & return after tBook["order"]
         put empty into tBook["text"][tTitle]
         put true into tHead
         next repeat
      end if
      if tTitle is empty then next repeat                       -- the notes at the top of the file
      if tHead then
         if tLine is empty then
            put false into tHead
            next repeat
         end if
         set the itemDel to ":"
         if item 1 of tLine is among the items of "words:menu:see" then
            put word 1 to -1 of (item 2 to -1 of tLine) & return after tBook[item 1 of tLine][tTitle]
            set the itemDel to comma
            next repeat
         end if
         set the itemDel to comma
         put false into tHead
      end if
      put tLine & return after tBook["text"][tTitle]
   end repeat
   delete the last char of tBook["order"]
   return tBook
end Help.Read

-- what is wrong with a help file, one line each: a link or a "see" to a page that is not there, a title used twice, a page
-- with no text
function Help.Problems pFile
   local tBook, tTitle, tOut, tSeen, tLink
   put Help.Read(pFile) into tBook
   repeat for each line tTitle in tBook["order"]
      if tSeen[tTitle] is true then put "twice:" && tTitle & return after tOut
      put true into tSeen[tTitle]
      if word 1 of tBook["text"][tTitle] is empty then put "no text:" && tTitle & return after tOut
      repeat for each line tLink in helpLinks(tBook["text"][tTitle]) & return & helpSee(tBook["see"][tTitle])
         if tLink is not empty and tLink is not among the lines of tBook["order"] then put tTitle & ": no page called" && tLink & return after tOut
      end repeat
   end repeat
   delete the last char of tOut
   return tOut
end Help.Problems

-- the page that explains a menu word ("File > Open Pack..."), empty when none does
function Help.ForMenu pFile, pMenu
   local tBook, tTitle
   put Help.Read(pFile) into tBook
   repeat for each line tTitle in tBook["order"]
      if pMenu is among the lines of tBook["menu"][tTitle] then return tTitle
   end repeat
   return empty
end Help.ForMenu

-- the pages [[linked]] in a text, one a line
private function helpLinks pText
   local tOut, tAt, tEnd, tLink
   repeat forever
      put offset("[[", pText) into tAt
      if tAt is 0 then exit repeat
      delete char 1 to tAt + 1 of pText
      put offset("]]", pText) into tEnd
      if tEnd is 0 then exit repeat
      put char 1 to tEnd - 1 of pText into tLink
      set the itemDel to "|"
      put item 1 of tLink & return after tOut
      set the itemDel to comma
      delete char 1 to tEnd + 1 of pText
   end repeat
   return tOut
end helpLinks

private function helpSee pLines
   local tOut, tOne
   replace return with ";" in pLines
   set the itemDel to ";"
   repeat for each item tOne in pLines
      if word 1 of tOne is not empty then put word 1 to -1 of tOne & return after tOut
   end repeat
   set the itemDel to comma
   return tOut
end helpSee

-------------------------------------------------------------------- the window

command Help.Open pProgram, pFile, pTitle
   if there is not a file pFile then return "no help file:" && pFile
   put Help.Read(pFile) into sBook[pProgram]
   put pFile into sBook[pProgram]["file"]
   if there is not a stack Help.Stack(pProgram) then Help.Build pProgram
   set the visible of stack Help.Stack(pProgram) to true          -- a palette made invisible stays invisible
   if the mode of stack Help.Stack(pProgram) is not 4 then palette stack Help.Stack(pProgram)
   if pTitle is empty then put line 1 of sBook[pProgram]["order"] into pTitle
   put empty into field "HelpFind" of stack Help.Stack(pProgram)
   Help.Fill pProgram
   Help.Go pProgram, pTitle
   return empty
end Help.Open

function Help.Stack pProgram
   return "Help" && pProgram
end Help.Stack

command Help.Close pProgram
   if there is a stack Help.Stack(pProgram) then delete stack Help.Stack(pProgram)
end Help.Close

private function helpColour pKey, pElse
   local tColour, tErr
   try
      put Theme.Get(pKey) into tColour                             -- LIB_THEME, when the program uses it
   catch tErr
   end try
   if tColour is empty then return pElse
   return tColour
end helpColour

command Help.Build pProgram
   local tS, tWas, tBack, tPanel, tText, tDim, tLine, tHilite, tAccent, tMe, tQ, tLeft
   put Help.Stack(pProgram) into tS
   put the defaultStack into tWas
   put quote & pProgram & quote into tQ
   put helpColour("bg", "15,9,21") into tBack
   put helpColour("panel", "42,42,48") into tPanel
   put helpColour("text", "220,220,224") into tText
   put helpColour("dim", "150,150,160") into tDim
   put helpColour("border", "28,29,38") into tLine
   put helpColour("hilite", "60,100,160") into tHilite
   put helpColour("accent", "64,224,255") into tAccent
   create invisible stack tS
   set the defaultStack to tS
   set the title of stack tS to "FOR OWNER |" && pProgram && "Help"
   dispatch "Users.TitleStack" with tS, pProgram && "Help"
   put max(0, item 3 of the screenRect - kW - 12) into tLeft
   set the rect of stack tS to tLeft, 64, tLeft + kW, 64 + kH
   set the resizable of stack tS to false
   set the destroyStack of stack tS to true                        -- closing it frees it (LIB_ALPHA 12b)
   set the backgroundColor of stack tS to tBack
   set the foregroundColor of stack tS to tText
   set the hiliteColor of stack tS to tHilite
   set the linkColor of stack tS to tAccent
   set the linkVisitedColor of stack tS to tAccent
   set the linkHiliteColor of stack tS to "255,255,255"
   set the script of stack tS to "on closeStackRequest" & return & "set the destroyStack of me to true" & return & "pass closeStackRequest" & return & "end closeStackRequest" & return & \
         "on linkClicked pPage" & return & "Help.Go" && tQ & ", pPage" & return & "end linkClicked"
   -- template colours first (the owner's rule), then the controls
   reset the templateField
   set the backgroundColor of the templateField to tPanel
   set the foregroundColor of the templateField to tText
   set the borderColor of the templateField to tLine
   set the hiliteColor of the templateField to tHilite
   set the threeD of the templateField to false
   set the showFocusBorder of the templateField to false
   set the textSize of the templateField to 12
   create field "HelpFindLabel"
   set the rect of it to 8, 8, 46, 30
   set the opaque of it to false
   set the showBorder of it to false
   set the lockText of it to true
   set the traversalOn of it to false
   put "Find" into field "HelpFindLabel"
   create field "HelpFind"
   set the rect of it to 46, 8, 220, 30
   set the script of it to "on textChanged" & return & "Help.Fill" && tQ & return & "end textChanged"
   set the tooltip of it to "Any word: titles first, then pages that have it in their text"
   create field "HelpIndex"
   set the rect of it to 8, 36, 220, kH - 8
   set the lockText of it to true
   set the listBehavior of it to true
   set the dontWrap of it to true
   set the vScrollbar of it to true
   set the script of it to "on selectionChanged" & return & "Help.Pick" && tQ & return & "end selectionChanged"
   create field "HelpPage"
   set the rect of it to 228, 36, kW - 8, kH - 8
   set the lockText of it to true
   set the traversalOn of it to false                               -- so its links take the click
   set the vScrollbar of it to true
   set the margins of it to 12
   reset the templateField
   reset the templateButton
   set the style of the templateButton to "standard"
   set the backgroundColor of the templateButton to tPanel
   set the foregroundColor of the templateButton to tText
   set the borderColor of the templateButton to tLine
   set the textSize of the templateButton to 12
   create button "Back"
   set the rect of it to 228, 8, 288, 30
   set the script of it to "on mouseUp" & return & "Help.Back" && tQ & return & "end mouseUp"
   create button "First Page"
   set the rect of it to 294, 8, 380, 30
   set the script of it to "on mouseUp" & return & "Help.Go" && tQ & ", line 1 of Help.Titles(" & tQ & ")" & return & "end mouseUp"
   reset the templateButton
   set the defaultStack to tWas
end Help.Build

function Help.Titles pProgram
   return sBook[pProgram]["order"]
end Help.Titles

-- the page shown now
function Help.Now pProgram
   return sBook[pProgram]["now"]
end Help.Now

-- the index: every page A to Z, or those that have the Find box's words: in the title, then in their search words or the
-- menu words they explain, then in the text
command Help.Fill pProgram
   local tFind, tTitle, tA, tB, tC, tOut
   put word 1 to -1 of field "HelpFind" of stack Help.Stack(pProgram) into tFind
   repeat for each line tTitle in sBook[pProgram]["order"]
      if tFind is empty or tFind is in tTitle then
         put tTitle & return after tA
      else if tFind is in sBook[pProgram]["words"][tTitle] or tFind is in sBook[pProgram]["menu"][tTitle] then
         put tTitle & return after tB
      else if tFind is in sBook[pProgram]["text"][tTitle] then
         put tTitle & return after tC
      end if
   end repeat
   sort lines of tA
   sort lines of tB
   sort lines of tC
   put tA & tB & tC into tOut
   if tOut is empty then
      put "(no page has that word)" into tOut
   else
      delete the last char of tOut
   end if
   put tOut into field "HelpIndex" of stack Help.Stack(pProgram)
   helpHilite pProgram
end Help.Fill

private command helpHilite pProgram
   local tN, tF, tScroll
   put the long id of field "HelpIndex" of stack Help.Stack(pProgram) into tF
   set the wholeMatches to true
   put lineOffset(sBook[pProgram]["now"], the text of tF) into tN
   set the wholeMatches to false
   if tN is 0 then
      set the hilitedLines of tF to empty
      exit helpHilite
   end if
   if the hilitedLines of tF is tN then exit helpHilite
   set the hilitedLines of tF to tN
   put (tN - 5) * the effective textHeight of tF into tScroll
   if tScroll > the vScroll of tF + 80 or tScroll < the vScroll of tF - 80 then set the vScroll of tF to max(0, tScroll)
end helpHilite

-- a click (or an arrow key) in the index
command Help.Pick pProgram
   local tLine
   put the hilitedText of field "HelpIndex" of stack Help.Stack(pProgram) into tLine
   if tLine is among the lines of sBook[pProgram]["order"] then Help.Go pProgram, tLine
end Help.Pick

command Help.Go pProgram, pTitle
   if pTitle is not among the lines of sBook[pProgram]["order"] then exit Help.Go
   if sBook[pProgram]["now"] is not empty and sBook[pProgram]["now"] is not pTitle then put sBook[pProgram]["now"] & return before sBook[pProgram]["back"]
   helpShow pProgram, pTitle
end Help.Go

command Help.Back pProgram
   local tTitle
   put line 1 of sBook[pProgram]["back"] into tTitle
   if tTitle is empty then exit Help.Back
   delete line 1 of sBook[pProgram]["back"]
   helpShow pProgram, tTitle
end Help.Back

private command helpShow pProgram, pTitle
   put pTitle into sBook[pProgram]["now"]
   set the htmlText of field "HelpPage" of stack Help.Stack(pProgram) to Help.Html(sBook[pProgram], pTitle)
   set the vScroll of field "HelpPage" of stack Help.Stack(pProgram) to 0
   helpHilite pProgram
end helpShow

-- a page as htmlText
function Help.Html pBook, pTitle
   local tOut, tLine, tSee, tOne, tMenu
   put "<p><font size=" & quote & "18" & quote & "><b>" & helpSafe(pTitle) & "</b></font></p>" & return into tOut
   repeat for each line tMenu in pBook["menu"][pTitle]
      put "<p><i>" & helpSafe(tMenu) & "</i></p>" & return after tOut
   end repeat
   put "<p></p>" & return after tOut
   repeat for each line tLine in pBook["text"][pTitle]
      if char 1 to 2 of tLine is "- " then put numToCodepoint(8226) & " " into char 1 to 2 of tLine
      put "<p>" & helpLinked(tLine) & "</p>" & return after tOut
   end repeat
   put helpSee(pBook["see"][pTitle]) into tSee
   if tSee is not empty then
      put "<p></p>" & return & "<p><b>See also</b></p>" & return after tOut
      repeat for each line tOne in tSee
         put "<p>" & helpLinked("[[" & tOne & "]]") & "</p>" & return after tOut
      end repeat
   end if
   return tOut
end Help.Html

private function helpLinked pLine
   local tOut, tAt, tEnd, tLink
   repeat forever
      put offset("[[", pLine) into tAt
      if tAt > 0 then
         put offset("]]", pLine, tAt) into tEnd
      else
         put 0 into tEnd
      end if
      if tEnd is 0 then
         put helpSafe(pLine) after tOut
         exit repeat
      end if
      if tAt > 1 then put helpSafe(char 1 to tAt - 1 of pLine) after tOut
      put char tAt + 2 to tAt + tEnd - 1 of pLine into tLink
      set the itemDel to "|"
      put "<a href=" & quote & helpSafe(item 1 of tLink) & quote & ">" & helpSafe(item -1 of tLink) & "</a>" after tOut
      set the itemDel to comma
      delete char 1 to tAt + tEnd + 1 of pLine
   end repeat
   return tOut
end helpLinked

private function helpSafe pText
   local tOut, tCh, tN
   repeat for each char tCh in pText
      switch tCh
         case "&"
            put "&amp;" after tOut
            break
         case "<"
            put "&lt;" after tOut
            break
         case ">"
            put "&gt;" after tOut
            break
         case quote
            put "&quot;" after tOut
            break
         default
            put codepointToNum(tCh) into tN
            if tN > 126 then
               put "&#" & tN & ";" after tOut
            else
               put tCh after tOut
            end if
      end switch
   end repeat
   return tOut
end helpSafe
