
#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

User Function Q100GAUD()
	Local aArea := GetArea()

	If ExistFunc("U_PPE8973")
		U_PPE8973()
	EndIf

	RestArea(aArea)
Return Nil
