#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PPE32702
 *
 * Função que será disparada pelo processo de geração do Conhecimento de Frete Eletrônico (CTe).
 *
 * @author Carlos Daniel
 * @since 29/09/2025
 * @version 1.0.0
 */
User Function PPE32702()
	Local aArea 		:= GetArea()
	Local lRet  		:= .T.
	If (GetMV("HP_INTREGR") !=.T.)
		lRet := .F.
		SetMV("HP_INTREGR", .T.)
		Help( ,, 'HELP',, "O Documento de Frete não pode ser integrado, pois não a regras suficiente" + ;
			" É necessário olhar os log gerado C:\temp\GFE\regras_cte", 1, 0)
	EndIf
	RestArea(aArea)
Return lRet
