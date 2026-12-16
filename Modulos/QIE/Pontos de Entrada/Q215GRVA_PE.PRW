#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * Q215GRVA
 *
 * Este ponto de entrada envia os dados "Cod.Produto / Revisão produto / Cod.Fornecedor / Loja Fornecedor / Data Entrada / Lote / Nr Nota / Serie NF / Item NF / Tipo NF e 
  Opção do Menu"
 *
 * @author Carlos Daniel
 * @since 28/10/2025
 * @version 1.0.0
 */
User Function Q215GRVA()
	Local aArea := GetArea()
	Local lRet  := .T.

	If ExistFunc("u_PPE88001")
		lRet := u_PPE88001()
	EndIf

	RestArea(aArea)
Return lRet
