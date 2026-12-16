#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * User Function MNTA4207
 *
 * Ponto de entrada na Abertura de Ordem de Serviço.
 *
 * @author Carlos Daniel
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
