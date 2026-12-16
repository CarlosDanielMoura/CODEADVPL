#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * User Function MNTA8802
 *
 * Ponto de Entrada para reabertura de Ordem de Serviço.
 *
 * @author Carlos Daniel
 * @since 16/05/2025
 * @version 1.0.0
 */

User Function MNTA8802()
	Local aArea := GetArea()
	Local lRet  := .T.

	If ExistFunc("U_PPE62003")
		lRet := U_PPE62003()
	EndIf

	RestArea(aArea)
Return lRet
