//+------------------------------------------------------------------+
//|                                                 how-git-work.mq5 |
//|                                             Copyright 03-10-2025 |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 03-10-2025"
#property link      "https://www.mql5.com"
#property version   "1.01"
#property description "EA Gold Trader - Gestion de position unique avec SL/TP"

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>

//+------------------------------------------------------------------+
//| Input parameters                                                 |
//+------------------------------------------------------------------+
input group "Trading Settings"
   input double   InpLotSize        = 0.01;           // Lot size
   input int      InpStopLoss       = 50;             // Stop Loss (points)
   input int      InpTakeProfit     = 100;            // Take Profit (points)
   input string   InpSymbolTrade    = "XAUUSD";       // Symbol to trade
   input ENUM_ORDER_TYPE InpOrderType = ORDER_TYPE_BUY; // Order type

//+------------------------------------------------------------------+
//| Global objects                                                   |
//+------------------------------------------------------------------+
CTrade         trade;
CPositionInfo  position;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
//--- Set magic number for EA identification
   trade.SetExpertMagicNumber(20251003);
   
//--- Validate input parameters
   if(InpLotSize <= 0)
     {
      Print("❌ Error: Lot size must be > 0");
      return(INIT_FAILED);
     }
   
   if(InpStopLoss < 0 || InpTakeProfit < 0)
     {
      Print("❌ Error: SL/TP cannot be negative");
      return(INIT_FAILED);
     }
     
//---
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
//---
   Print("👋 EA deinitialized - reason: ", reason);
  }
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
//--- Check if we should trade on this symbol
   if(Symbol() != InpSymbolTrade) return;
   
//--- Check if a position is already open for this EA
   if(PositionExists()) return;
   
//--- Execute trade logic
   ExecuteTrade();
  }
//+------------------------------------------------------------------+
//| Check if position exists for this EA                             |
//+------------------------------------------------------------------+
bool PositionExists()
  {
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && position.Select(ticket))
        {
         if(position.Symbol() == InpSymbolTrade && 
            position.Magic() == 20251003)
           {
            return true; // Position already exists
           }
        }
     }
   return false;
  }
//+------------------------------------------------------------------+
//| Execute trade                                                    |
//+------------------------------------------------------------------+
void ExecuteTrade()
  {
   double ask = SymbolInfoDouble(InpSymbolTrade, SYMBOL_ASK);
   double bid = SymbolInfoDouble(InpSymbolTrade, SYMBOL_BID);
   double point = SymbolInfoDouble(InpSymbolTrade, SYMBOL_POINT);
   int digits = (int)SymbolInfoInteger(InpSymbolTrade, SYMBOL_DIGITS);
   
   if(ask == 0 || bid == 0)
     {
      Print("❌ Error: Cannot get price for ", InpSymbolTrade);
      return;
     }
   
//--- Calculate SL and TP prices
   double sl = 0, tp = 0;
   
   if(InpOrderType == ORDER_TYPE_BUY)
     {
      if(InpStopLoss > 0)  sl = NormalizeDouble(ask - InpStopLoss * point, digits);
      if(InpTakeProfit > 0) tp = NormalizeDouble(ask + InpTakeProfit * point, digits);
      
      if(trade.Buy(InpLotSize, InpSymbolTrade, ask, sl, tp, "Gold Buy"))
        {
         Print("✅ Buy order sent: ", InpLotSize, " lots on ", InpSymbolTrade);
         Print("   SL: ", sl, " | TP: ", tp);
        }
      else
        {
         Print("❌ Buy order failed: ", trade.ResultRetcodeDescription());
        }
     }
   else if(InpOrderType == ORDER_TYPE_SELL)
     {
      if(InpStopLoss > 0)  sl = NormalizeDouble(bid + InpStopLoss * point, digits);
      if(InpTakeProfit > 0) tp = NormalizeDouble(bid - InpTakeProfit * point, digits);
      
      if(trade.Sell(InpLotSize, InpSymbolTrade, bid, sl, tp, "Gold Sell"))
        {
         Print("✅ Sell order sent: ", InpLotSize, " lots on ", InpSymbolTrade);
         Print("   SL: ", sl, " | TP: ", tp);
        }
      else
        {
         Print("❌ Sell order failed: ", trade.ResultRetcodeDescription());
        }
     }
  }
//+------------------------------------------------------------------+
//| Trade function (event handler)                                   |
//+------------------------------------------------------------------+
void OnTrade()
  {
//--- Optional: Handle trade events if needed
  }
//+------------------------------------------------------------------+