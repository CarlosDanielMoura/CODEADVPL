#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * Q100LEG
 *
 * Ponto de entrada que modifica a legenda na Auditoria
 *
 * @author Carlos Daniel
 * @since 17/07/2025
 * @version 1.0.0
 */
User Function Q100LEG()
	Local aArea := GetArea()
	Local aLeganda  := {}

	If ExistFunc("U_PPE8971")
		aLeganda := U_PPE8971()
	EndIf

	RestArea(aArea)
Return aLeganda


