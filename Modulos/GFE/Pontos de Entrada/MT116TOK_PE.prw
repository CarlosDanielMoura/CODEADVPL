#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * MT116TOK
 *
 * Este ponto de entrada pertence a rotina de digitação de conhecimento de frete, MATA116(). Executado na rotina de validação dos dados do conhecimento, A116TUDOK().
 *
 * @author Carlos Daniel
 * @since 25/09/2025
 * @version 1.1.0
 * @history 07/12/2026, dm809144, GAP 905 - copia o D1_OPER para o DKD_XOPER (PPE90511)
 */
User Function MT116TOK()
	Local aArea := GetArea()
	Local lRet  := .T.

	// GAP 905 - O MATA116 não executa o MT100TOK; grava o tipo de operação na DKD
	If ExistFunc("u_PPE90511")
		u_PPE90511()
	EndIf

	If ExistFunc("u_PPE32702")
		lRet := u_PPE32702()
	EndIf


	RestArea(aArea)
Return lRet
