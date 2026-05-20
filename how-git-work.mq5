//+------------------------------------------------------------------+
//|                                              how-git-work.mq5    |
//|                                             Copyright 03-10-2025 |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 03-10-2025"
#property link      "https://www.mql5.com"
#property version   "1.04"

// On inclut la classe standard de trading pour manipuler les ordres proprement
#include <Trade\Trade.mqh>
CTrade trade;

//--- Paramètres d'entrée réglables
input group "--- Paramètres de Trading ---"
input double   InpLotSize        = 0.01;       // Volume du lot
input int      InpStopLossPoints = 200;        // Stop Loss en Points (ex: 200 points = 20 pips)
input int      InpTakeProfitPoints= 400;       // Take Profit en Points (ex: 400 points = 40 pips)
input ulong    InpMagicNumber    = 123456;     // Identifiant unique de l'EA

input group "--- Mode Diagnostic / Git Debug ---"
input bool     InpEnableLogTracker = true;     // Activer le suivi de l'ordre des événements (ON/OFF)

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // On configure le Magic Number pour que l'EA reconnaisse ses propres positions
   trade.SetExpertMagicNumber(InpMagicNumber);
   
   // Initialisation du générateur de nombres aléatoires
   MathSrand(GetTickCount());
   
   LogEvent("OnInit - EA Initialisé avec succès.");
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   LogEvent("OnDeinit - EA Arrêté.");
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   LogEvent("OnTick - Nouveau tick reçu.");

   // 1. Sécurité : Vérifier si une position est déjà ouverte sur ce symbole par cet EA
   if(PositionsTotal() > 0)
     {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
         if(PositionGetSymbol(i) == _Symbol)
           {
            if(PositionGetInteger(POSITION_MAGIC) == InpMagicNumber)
              {
               // Une position existe déjà, on quitte sans rien faire
               return;
              }
           }
        }
     }

   // 2. Récupération des prix actuels
   MqlTick latest_price;
   if(!SymbolInfoTick(_Symbol, latest_price))
     {
      return;
     }

   // 3. Détermination de la direction de manière aléatoire
   int randomDirection = MathRand() % 2; 
   double point = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   double price = 0.0;
   double sl = 0.0;
   double tp = 0.0;
   
   if(randomDirection == 0)
     {
      price = NormalizeDouble(latest_price.ask, _Digits);
      sl = (InpStopLossPoints > 0) ? NormalizeDouble(price - (InpStopLossPoints * point), _Digits) : 0.0;
      tp = (InpTakeProfitPoints > 0) ? NormalizeDouble(price + (InpTakeProfitPoints * point), _Digits) : 0.0;
      
      LogEvent("OnTick - Tentative d'ouverture d'un ACHAT.");
      trade.Buy(InpLotSize, _Symbol, price, sl, tp, "Git EA Random Buy");
     }
   else
     {
      price = NormalizeDouble(latest_price.bid, _Digits);
      sl = (InpStopLossPoints > 0) ? NormalizeDouble(price + (InpTakeProfitPoints * point), _Digits) : 0.0;
      tp = (InpTakeProfitPoints > 0) ? NormalizeDouble(price - (InpTakeProfitPoints * point), _Digits) : 0.0;
      
      LogEvent("OnTick - Tentative d'ouverture d'une VENTE.");
      trade.Sell(InpLotSize, _Symbol, price, sl, tp, "Git EA Random Sell");
     }
  }
//+------------------------------------------------------------------+
//| Trade function                                                   |
//+------------------------------------------------------------------+
void OnTrade()
  {
   LogEvent("OnTrade - Changement détecté dans la liste des positions ou des ordres.");
  }
//+------------------------------------------------------------------+
//| TradeTransaction function                                        |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction& trans,
                        const MqlTradeRequest& request,
                        const MqlTradeResult& result)
  {
   // On intercepte le type de transaction pour décoder ce qui se passe
   string desc = "Type: " + EnumToString(trans.type);
   
   // Correction : Utilisation des vrais types de l'énumération ENUM_TRADE_TRANSACTION_TYPE
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
     {
      desc += " [DEAL TRACE] Transaction exécutée et ajoutée à l'historique. Ticket Deal: " + (string)trans.deal;
      
      // On peut aller chercher si c'est une ouverture ou fermeture si le deal est valide
      if(HistoryDealSelect(trans.deal))
        {
         long entryType = HistoryDealGetInteger(trans.deal, DEAL_ENTRY);
         if(entryType == DEAL_ENTRY_IN) desc += " -> (Entrée / Ouverture)";
         if(entryType == DEAL_ENTRY_OUT) desc += " -> (Sortie / Fermeture ou SL/TP)";
        }
     }
   else if(trans.type == TRADE_TRANSACTION_REQUEST)
     {
      desc += " [REQUÊTE] Demande envoyée par l'EA ou reçue par le serveur.";
     }
     
   LogEvent("OnTradeTransaction - " + desc);
  }
//+------------------------------------------------------------------+
//| Fonction utilitaire de log avec microsecondes                    |
//+------------------------------------------------------------------+
void LogEvent(string text)
  {
   if(InpEnableLogTracker)
     {
      PrintFormat("[TRACKER] Microsec: %I64u | %s", GetMicrosecondCount(), text);
     }
  }
//+------------------------------------------------------------------+