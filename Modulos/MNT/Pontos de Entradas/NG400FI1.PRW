#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/*/{Protheus.doc} NG400FI1
	* Ponto de entrada executado após a confirmação da finalização da Ordem de Serviço (Tela de inf. da O.S.).
* @type user function
* @author Carlos Daniel
* @since 16/05/2025
* @version 1.0.0
/*/

User Function NG400FI1()
	Local aArea := GetArea()
	Local lRet  := .T.

	If ExistFunc("U_PPE62001")
		lRet := U_PPE62001()
	EndIf

	RestArea(aArea)
Return lRet
