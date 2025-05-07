#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * methodName
 *
 * (long_description)
 *
 * @author username
 * @since 05/05/2025
 * @version 1.0.0
 */
User Function MNTA4207()
	Local aArea := GetArea()
	Local lRet  := .T.

	If ExistFunc("U_PPE62000")
		lRet := U_PPE62000()
	EndIf


	RestArea(aArea)
Return lRet
