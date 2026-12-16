#include "totvs.ch"
#include "protheus.ch"
#include "topconn.ch"

/**
 * PPE88001
 *
 * Este ponto de entrada envia os dados "Cod.Produto / Revisão produto / Cod.Fornecedor / Loja Fornecedor / Data Entrada / Lote / Nr Nota / Serie NF / Item NF / Tipo NF e 
  Opção do Menu"
 *
 * @author Carlos Daniel  
 * @since 28/10/2025
 * @version 1.0.0
 */
User Function PPE88001()
	Local aArea           := GetArea()
	Local lRet            := .T.
	Local cProduto        := PARAMIXB[1]
	Local cRevProduto     := PARAMIXB[2]
	Local cCodFornecedor  := PARAMIXB[3]
	Local cLojaFornecedor := PARAMIXB[4]
	Local dDataEntrada    := PARAMIXB[5]
	Local cLote           := PARAMIXB[6]
	Local cNrNota         := PARAMIXB[7]
	Local cSerieNF        := PARAMIXB[8]
	Local nItemNF         := PARAMIXB[9]
	Local cTipoNF         := PARAMIXB[10]
	Local nOpcaoMenu      := PARAMIXB[11]


	If FWIsInCallStack("QIEA215")
		QI2->QI2_XSERIE :=  PARAMIXB[8]
		QI2->QI2_XNTFIS :=  PARAMIXB[7]
		QI2->QI2_XLOTE :=   PARAMIXB[6]
		QI2->QI2_QTREJE :=  AllTrim(QEL->QEL_QTREJ)
		QI2->QI2_XTAMAM :=  QEK->QEK_TAMAMO
	EndIf


	RestArea(aArea)
Return lRet
