#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PPE8971
 *
 * Ponto de entrada que executa a função U_PPE8971, se existir para alterar a legenda
 *
 * @author Carlos Daniel
 * @since 17/07/2025
 * @version 1.0.0
 */
User Function PPE8971()
	Local aLegenda := {}

	// Configuração da legenda baseada no status QUB_STATUS
	// Formato: {cor, condição, descrição} - A TOTVS usa aLegenda[i][1] para cor e aLegenda[i][3] para condição
	aAdd(aLegenda, {"BR_VERMELHO", "Sem Resultado"  , 'QUB->QUB_STATUS == "1"'})
	aAdd(aLegenda, {"BR_AMARELO" , "Resultados Parcialmente Respondidos", 'QUB->QUB_STATUS == "2"'})
	aAdd(aLegenda, {"BR_PRETO"   , "Liberado pra Encerramento" , 'QUB->QUB_STATUS == "3"'})
	aAdd(aLegenda, {"BR_VERDE"   , "Encerrado", 'QUB->QUB_STATUS == "4"'})

Return aLegenda
