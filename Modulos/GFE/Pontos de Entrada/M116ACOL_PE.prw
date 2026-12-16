#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * M116ACOL
 *
 * Este ponto de entrada tem o objetivo de permitir a manipulação do aCols que será carregado para cada documento de entrada selecionado pela rotina de 
   Conhecimento de Frete.

 * Ex.: Possibilita identificar o documento que está sendo processado, para adicionar campos customizados pré-existentes no ambiente com seus conteúdos 
   preenchidos no aCols do conhecimento de frete.
 *
 * @author Carlos Daniel
 * @since 10/09/2025
 * @version 1.0.0
 */
User Function M116ACOL()

	If ExistFunc("U_PPE32701")
		U_PPE32701()
	EndIf
Return Nil


