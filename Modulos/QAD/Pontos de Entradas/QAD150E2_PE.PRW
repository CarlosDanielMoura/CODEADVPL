
#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

User Function QAD150E2()
	Local aArea := GetArea()

	If ExistFunc("U_PPE8972")
		 U_PPE8972()
	EndIf

	RestArea(aArea)
Return Nil
