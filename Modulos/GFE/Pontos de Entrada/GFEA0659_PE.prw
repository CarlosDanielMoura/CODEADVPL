
#include 'protheus.ch'
#include 'parmtype.ch'


/*
   => 
*/

user function GFEA0659()
	local aRotina:= {}

	If ExistFunc("u_PPE99801")
		aRotina := u_PPE99801()
	EndIf
Return aRotina
