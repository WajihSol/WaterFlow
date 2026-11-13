/**
 * @license
 * SPDX-License-Identifier: Apache-2.0
 */

import React, { useState, useEffect } from 'react';
import QRCode from 'qrcode';
import {
  Droplet,
  Calendar,
  TrendingUp,
  Settings,
  Flame,
  Trophy,
  Plus,
  Trash2,
  Award,
  Check,
  Sun,
  Moon,
  Smartphone,
  Sparkles,
  Info,
  Clock,
  Volume2,
  Coffee,
  CheckCircle2,
  Share2,
  ChevronRight,
  RefreshCw,
  Zap,
  CheckSquare,
  HelpCircle,
  FileText
} from 'lucide-react';
import { flutterFiles } from './flutter_templates';
import { WaterLog, DailyTotal, Badge, UserSettings, WaterStats, SimulatedNotification } from './types';

// Initial pre-populated history to make stats look rich and populated
const getPrePopulatedLogs = (): WaterLog[] => {
  const logs: WaterLog[] = [];
  const today = new Date();
  
  // High-fidelity pre-population for past 14 days
  // Goal achieved on most days, some days partially logged
  for (let i = 14; i >= 0; i--) {
    const date = new Date();
    date.setDate(today.getDate() - i);
    const dateString = date.toISOString().split('T')[0];
    
    // Skip a couple of days to make streaks realistic (e.g. day 8 to simulate active streak of 7 days)
    if (i === 8 || i === 13) continue;

    // Standard daily intake of 1800ml - 2300ml
    const isToday = i === 0;
    const targetAmount = isToday ? 1200 : (i % 3 === 0 ? 2100 : i % 2 === 0 ? 2200 : 1500);
    
    // Generate individual log timestamps
    let remaining = targetAmount;
    let hour = 8;
    while (remaining > 0) {
      const amount = Math.min(remaining, remaining > 500 ? 500 : remaining);
      const logDate = new Date(date);
      logDate.setHours(hour, 15, 0);
      logs.push({
        id: `prep-${i}-${hour}`,
        amount,
        timestamp: logDate.toISOString()
      });
      remaining -= amount;
      hour += 3;
    }
  }
  return logs;
};

const defaultBadges: Badge[] = [
  {
    id: 'first_sip',
    title: 'First Sip',
    description: 'Logged your very first glass of water',
    iconName: 'Droplet',
    unlockedAt: null
  },
  {
    id: 'goal_getter',
    title: 'Goal Getter',
    description: 'Successfully reached your current daily goal',
    iconName: 'Trophy',
    unlockedAt: null
  },
  {
    id: 'streak_7',
    title: '7-Day Champion',
    description: 'Maintained a active 7-day hydration streak',
    iconName: 'Flame',
    unlockedAt: null
  },
  {
    id: 'streak_30',
    title: 'Hydration Elite',
    description: 'Maintained a active 30-day hydration streak',
    iconName: 'Award',
    unlockedAt: null
  }
];

const motivationalQuotes = [
  "Water is the driving force of all nature. Keep sipping!",
  "Stay active, stay hydrated, stay fresh! ✨",
  "Drinking water before meals can boost your metabolism.",
  "Feeling tired? A tall glass of water is the ultimate energy booster.",
  "Stay refreshed! Even a 2% drop in hydration can reduce focus.",
  "Your brain is 75% water. Power up your synapses with a cool sip!",
  "Sip by sip, you are taking care of your skin and wellness today."
];

export default function App() {
  // ---- Offline Storage States ----
  const [logs, setLogs] = useState<WaterLog[]>(() => {
    const saved = localStorage.getItem('waterflow_logs');
    if (saved) {
      try { return JSON.parse(saved); } catch (e) { console.error(e); }
    }
    return getPrePopulatedLogs();
  });

  const [settings, setSettings] = useState<UserSettings>(() => {
    const saved = localStorage.getItem('waterflow_settings');
    if (saved) {
      try { return JSON.parse(saved); } catch (e) { console.error(e); }
    }
    return {
      dailyGoal: 2000,
      units: 'ml',
      notificationsEnabled: true,
      notificationInterval: 60,
      isDarkMode: false
    };
  });

  const [badges, setBadges] = useState<Badge[]>(() => {
    const saved = localStorage.getItem('waterflow_badges');
    if (saved) {
      try { return JSON.parse(saved); } catch (e) { console.error(e); }
    }
    return defaultBadges;
  });

  const [notifications, setNotifications] = useState<SimulatedNotification[]>(() => {
    const saved = localStorage.getItem('waterflow_notifications');
    if (saved) {
      try { return JSON.parse(saved); } catch (e) { console.error(e); }
    }
    return [
      {
        id: '1',
        title: 'Time to drink! 💧',
        body: 'Log a glass of clean fresh water to maintain your active streak.',
        timestamp: new Date(Date.now() - 3600000).toISOString(),
        read: false
      }
    ];
  });

  // Saving state changes
  useEffect(() => {
    localStorage.setItem('waterflow_logs', JSON.stringify(logs));
  }, [logs]);

  useEffect(() => {
    localStorage.setItem('waterflow_settings', JSON.stringify(settings));
  }, [settings]);

  useEffect(() => {
    localStorage.setItem('waterflow_badges', JSON.stringify(badges));
  }, [badges]);

  useEffect(() => {
    localStorage.setItem('waterflow_notifications', JSON.stringify(notifications));
  }, [notifications]);

  // ---- UI App States ----
  const [activeTab, setActiveTab] = useState<'home' | 'history' | 'statistics' | 'settings'>('home');
  const [customAmount, setCustomAmount] = useState<string>('');
  const [activeQuote, setActiveQuote] = useState(motivationalQuotes[0]);
  const [customGoalInput, setCustomGoalInput] = useState(settings.dailyGoal.toString());
  const [showNotificationToast, setShowNotificationToast] = useState(false);
  const [toastMessage, setToastMessage] = useState({ title: '', body: '' });
  const [showQRCodeModal, setShowQRCodeModal] = useState(false);
  const [qrCodeDataUrl, setQrCodeDataUrl] = useState<string>('');

  useEffect(() => {
    const generateQR = async () => {
      try {
        const url = typeof window !== 'undefined' ? window.location.href : 'https://ais-dev-iggbwmvszrzdiwlpcopizl-944696869739.europe-west2.run.app';
        const dataUrl = await QRCode.toDataURL(url, {
          margin: 2,
          width: 300,
          color: {
            dark: '#0f172a', // slate-900
            light: '#ffffff'
          }
        });
        setQrCodeDataUrl(dataUrl);
      } catch (err) {
        console.error('Failed to generate local QR code', err);
      }
    };
    generateQR();
  }, []);
  
  // Flutter source panel state
  const [showFlutterSource, setShowFlutterSource] = useState(false);
  const [selectedFlutterFile, setSelectedFlutterFile] = useState(flutterFiles[1]); // theme.dart default
  const [copiedIndex, setCopiedIndex] = useState<number | null>(null);

  // Time ticking simulation for the top status bar in the iPhone frame
  const [simulatedTime, setSimulatedTime] = useState('09:41');
  useEffect(() => {
    const interval = setInterval(() => {
      const now = new Date();
      let hours = now.getHours();
      const minutes = now.getMinutes().toString().padStart(2, '0');
      const ampm = hours >= 12 ? 'PM' : 'AM';
      hours = hours % 12;
      hours = hours ? hours : 12; // standard 12 hr formatting
      setSimulatedTime(`${hours}:${minutes} ${ampm}`);
    }, 1000);
    return () => clearInterval(interval);
  }, []);

  // Set randomized quotes on new logs
  const rotateQuote = () => {
    const index = Math.floor(Math.random() * motivationalQuotes.length);
    setActiveQuote(motivationalQuotes[index]);
  };

  // ---- Calculated Stat Metrics & Formulas ----
  const todayString = new Date().toISOString().split('T')[0];
  
  const getTodayTotal = () => {
    return logs
      .filter(log => log.timestamp.split('T')[0] === todayString)
      .reduce((sum, log) => sum + log.amount, 0);
  };

  // Convert capacity display safely between ml & Liters
  const formatValue = (ml: number) => {
    if (settings.units === 'L') {
      return `${(ml / 1000).toFixed(2)} L`;
    }
    return `${ml} ml`;
  };

  const getPercentageString = () => {
    const total = getTodayTotal();
    const pct = Math.min((total / settings.dailyGoal) * 100, 100);
    return `${pct.toFixed(1)}%`;
  };

  const remainingNeeded = () => {
    const total = getTodayTotal();
    const rem = settings.dailyGoal - total;
    return rem > 0 ? rem : 0;
  };

  // Live streak logic computation
  const getStreakData = (): WaterStats => {
    const grouped = logs.reduce((acc: { [key: string]: number }, log) => {
      const date = log.timestamp.split('T')[0];
      acc[date] = (acc[date] || 0) + log.amount;
      return acc;
    }, {});

    const sortedDates = Object.keys(grouped).sort((a, b) => b.localeCompare(a));
    if (sortedDates.length === 0) {
      return { currentStreak: 0, longestStreak: 0, averageIntake: 0, goalsAchieved: 0 };
    }

    // Goal achievements counter
    let goalsAchievedCount = 0;
    let sumTotal = 0;
    Object.keys(grouped).forEach(d => {
      sumTotal += grouped[d];
      if (grouped[d] >= settings.dailyGoal) {
        goalsAchievedCount++;
      }
    });

    const averageIntake = Math.round(sumTotal / Object.keys(grouped).length);

    // Current and longest streaks
    let currentStreak = 0;
    let longestStreak = 0;
    let tempStreak = 0;

    const todayDate = new Date();
    const yesterdayDate = new Date();
    yesterdayDate.setDate(todayDate.getDate() - 1);
    
    const todayStr = todayDate.toISOString().split('T')[0];
    const yesterdayStr = yesterdayDate.toISOString().split('T')[0];

    // Check if user has logged anything either today or yesterday to preserve chain
    const hasLogRecently = grouped[todayStr] !== undefined || grouped[yesterdayStr] !== undefined;
    
    if (hasLogRecently) {
      let checkDate = new Date();
      if (grouped[todayStr] === undefined && grouped[yesterdayStr] !== undefined) {
        checkDate = yesterdayDate;
      }
      
      let running = true;
      while (running) {
        const checkStr = checkDate.toISOString().split('T')[0];
        if (grouped[checkStr] !== undefined) {
          currentStreak++;
          checkDate.setDate(checkDate.getDate() - 1);
        } else {
          running = false;
        }
      }
    }

    // Longest streak
    // Loop through chronological dates
    const chronDates = [...sortedDates].reverse();
    let prevDate: Date | null = null;
    
    for (let i = 0; i < chronDates.length; i++) {
      const currentDate = new Date(chronDates[i]);
      if (prevDate === null) {
        tempStreak = 1;
      } else {
        const diffTime = Math.abs(currentDate.getTime() - prevDate.getTime());
        const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
        if (diffDays <= 1) {
          tempStreak++;
        } else {
          tempStreak = 1;
        }
      }
      if (tempStreak > longestStreak) {
        longestStreak = tempStreak;
      }
      prevDate = currentDate;
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    return {
      currentStreak,
      longestStreak,
      averageIntake,
      goalsAchieved: goalsAchievedCount
    };
  };

  const stats = getStreakData();

  // Weekly historical data generator for graph
  const getWeeklyProgress = () => {
    const days = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    const result = [];
    const today = new Date();

    // Group logs by YYYY-MM-DD
    const logsByDate = logs.reduce((acc: { [key: string]: number }, log) => {
      const d = log.timestamp.split('T')[0];
      acc[d] = (acc[d] || 0) + log.amount;
      return acc;
    }, {});

    // Last 7 days starting from Monday back or Sunday back
    for (let i = 6; i >= 0; i--) {
      const d = new Date();
      d.setDate(today.getDate() - i);
      const dStr = d.toISOString().split('T')[0];
      const name = days[d.getDay()];
      const amount = logsByDate[dStr] || 0;
      const pct = Math.min((amount / settings.dailyGoal) * 100, 100);
      result.push({ name, amount, pct, date: dStr });
    }
    return result;
  };

  const weeklyData = getWeeklyProgress();

  // Trigger simulated local notification popup
  const triggerNotification = (title: string, body: string) => {
    setNotifications(prev => [
      {
        id: Date.now().toString(),
        title,
        body,
        timestamp: new Date().toISOString(),
        read: false
      },
      ...prev
    ]);
    setToastMessage({ title, body });
    setShowNotificationToast(true);
    setTimeout(() => {
      setShowNotificationToast(false);
    }, 5500);
  };

  // Add water log helper
  const addWater = (amount: number) => {
    const newLog: WaterLog = {
      id: Date.now().toString(),
      amount,
      timestamp: new Date().toISOString()
    };

    const updatedLogs = [newLog, ...logs];
    setLogs(updatedLogs);
    rotateQuote();

    // Check unlocking of badges
    const newBadges = [...badges];
    let badgeNotification = "";

    // Badge 1: First Sip
    const firstSip = newBadges.find(b => b.id === 'first_sip');
    if (firstSip && !firstSip.unlockedAt) {
      firstSip.unlockedAt = new Date().toISOString();
      badgeNotification = "🏆 Badge Unlocked: First Sip!";
    }

    // Badge 2: Goal Getter
    const todayTotalAfter = getTodayTotal() + amount;
    const goalGetter = newBadges.find(b => b.id === 'goal_getter');
    if (goalGetter && !goalGetter.unlockedAt && todayTotalAfter >= settings.dailyGoal) {
      goalGetter.unlockedAt = new Date().toISOString();
      badgeNotification = "🏆 Badge Unlocked: Goal Getter!";
    }

    setBadges(newBadges);

    if (badgeNotification) {
      triggerNotification(badgeNotification, "You've reached a direct hydration milestone!");
    } else if (settings.notificationsEnabled && Math.random() > 0.65) {
      // Periodic simulated notification trigger
      triggerNotification(
        "Excellent hydration level! 🔥",
        `You just logged ${amount}ml. Keep it up to boost metabolic activity!`
      );
    }
  };

  // Delete water log
  const deleteLog = (id: string) => {
    setLogs(prev => prev.filter(log => log.id !== id));
  };

  // Handle custom customAmount click
  const handleCustomAdd = (e: React.FormEvent) => {
    e.preventDefault();
    const val = parseInt(customAmount);
    if (!isNaN(val) && val > 0) {
      addWater(val);
      setCustomAmount('');
    }
  };

  // Handle custom goal update
  const handleUpdateGoal = (e: React.FormEvent) => {
    e.preventDefault();
    const goalVal = parseInt(customGoalInput);
    if (!isNaN(goalVal) && goalVal > 100) {
      setSettings(prev => ({ ...prev, dailyGoal: goalVal }));
      triggerNotification("Daily goal modernized! 💧", `Target is now configured to ${goalVal}ml.`);
    }
  };

  // Simple auto-fill for demo purposes to simulate midnight reset or day skips
  const resetTodayLog = () => {
    setLogs(prev => prev.filter(log => log.timestamp.split('T')[0] !== todayString));
    triggerNotification("Progress reset", "Your daily progress for today has been set back to zero.");
  };

  const copyCodeToClipboard = (code: string, index: number) => {
    navigator.clipboard.writeText(code);
    setCopiedIndex(index);
    setTimeout(() => {
      setCopiedIndex(null);
    }, 2000);
  };

  return (
    <div id="waterflow-root" className="min-h-screen bg-[#F4F7F9] font-sans flex flex-col text-slate-800">
      
      {/* Top Banner simulated local notification alert */}
      {showNotificationToast && (
        <div className="fixed top-4 left-1/2 transform -translate-x-1/2 z-50 max-w-sm w-full bg-slate-900 text-white p-4 rounded-2xl shadow-2xl border border-slate-700 flex items-start gap-3 animate-bounce">
          <div className="w-10 h-10 bg-sky-500 rounded-full flex items-center justify-center shrink-0">
            <Droplet className="w-5 h-5 text-white" />
          </div>
          <div className="flex-1">
            <p className="text-sm font-black text-sky-400">{toastMessage.title}</p>
            <p className="text-xs text-slate-300 font-medium leading-tight mt-1">{toastMessage.body}</p>
          </div>
          <button onClick={() => setShowNotificationToast(false)} className="text-xs text-slate-400 hover:text-white font-bold">✕</button>
        </div>
      )}

      {/* Top Navigation Bar */}
      <nav id="navbar-top" className="h-20 bg-white border-b border-slate-200 px-6 sm:px-12 flex items-center justify-between static z-10">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 bg-sky-500 rounded-xl flex items-center justify-center shadow-lg shadow-sky-200">
            <svg className="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2.5" d="M19.428 15.428a2 2 0 00-1.022-.547l-2.387-.477a6 6 0 00-3.86.517l-.318.158a6 6 0 01-3.86.517L6.05 15.21a2 2 0 00-1.806.547M8 4h8l-1 1v5.172a2 2 0 00.586 1.414l5 5c1.26 1.26.367 3.414-1.415 3.414H4.828c-1.782 0-2.674-2.154-1.414-3.414l5-5A2 2 0 009 10.172V5L8 4z" />
            </svg>
          </div>
          <div>
            <span className="text-2xl font-black tracking-tight text-slate-900 block leading-tight">WaterFlow</span>
            <span className="text-[10px] font-bold text-sky-500 tracking-wider uppercase block">Offline Native Companion</span>
          </div>
        </div>

        {/* Action center tabs for web and export */}
        <div className="flex items-center gap-4 sm:gap-6">
          <button 
            onClick={() => setShowQRCodeModal(true)}
            className="flex items-center gap-2 px-4 py-2 bg-sky-500 text-white rounded-xl text-sm font-bold shadow-lg shadow-sky-100 hover:bg-sky-600 transition-all cursor-pointer animate-pulse"
          >
            <Smartphone className="w-4 h-4 text-white" />
            <span className="hidden sm:inline">Test on Phone (QR Code)</span>
            <span className="inline sm:hidden">Scan</span>
          </button>

          <button 
            onClick={() => setShowFlutterSource(prev => !prev)}
            className="flex items-center gap-2 px-4 py-2 bg-slate-900 text-white rounded-xl text-sm font-bold shadow-lg shadow-slate-200 hover:bg-slate-800 transition-all cursor-pointer"
          >
            <Smartphone className="w-4 h-4 text-sky-400" />
            <span className="hidden sm:inline">Get Flutter Code</span>
            <span className="inline sm:hidden">Code</span>
          </button>
          
          <div className="hidden md:flex items-center gap-3 border-l pl-6 border-slate-200">
            <div className="flex flex-col items-end">
              <span className="text-sm font-bold text-slate-900">Alex Johnson</span>
              <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest">Hydration Elite • Level 14</span>
            </div>
            <div className="w-10 h-10 bg-slate-200 rounded-full border-2 border-white shadow-md overflow-hidden relative">
              <div className="w-full h-full bg-gradient-to-br from-sky-400 to-indigo-500 flex items-center justify-center text-white font-bold text-sm">AJ</div>
            </div>
          </div>
        </div>
      </nav>

      {/* Main Grid Content Area */}
      <main id="main-content" className="flex-1 p-4 sm:p-8 max-w-7xl w-full mx-auto grid grid-cols-12 gap-6 sm:gap-8">
        
        {/* Left Column: Key Metrics */}
        <section id="metrics-panel" className="col-span-12 lg:col-span-3 flex flex-col gap-6">
          <div className="bg-white p-6 rounded-[32px] shadow-sm border border-slate-100 flex-1 flex flex-col justify-between">
            <div>
              <h3 className="text-xs font-black uppercase tracking-wider text-slate-400 mb-6">Hydration Milestones</h3>
              
              <div className="space-y-6">
                
                {/* Metric 1 */}
                <div className="flex items-center gap-4 p-3 hover:bg-slate-50 rounded-2xl transition-all">
                  <div className="w-12 h-12 bg-orange-50 rounded-2xl flex items-center justify-center text-orange-500 shadow-sm shadow-orange-100">
                    <Flame className="w-6 h-6 fill-current" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-slate-400">Current Streak</p>
                    <p className="text-xl font-bold text-slate-900">{stats.currentStreak} Days</p>
                  </div>
                </div>

                {/* Metric 2 */}
                <div className="flex items-center gap-4 p-3 hover:bg-slate-50 rounded-2xl transition-all">
                  <div className="w-12 h-12 bg-emerald-50 rounded-2xl flex items-center justify-center text-emerald-500 shadow-sm shadow-emerald-100">
                    <Trophy className="w-6 h-6" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-slate-400">Streak Record</p>
                    <p className="text-xl font-bold text-slate-900">{stats.longestStreak} Days Max</p>
                  </div>
                </div>

                {/* Metric 3 */}
                <div className="flex items-center gap-4 p-3 hover:bg-slate-50 rounded-2xl transition-all">
                  <div className="w-12 h-12 bg-sky-50 rounded-2xl flex items-center justify-center text-sky-500 shadow-sm shadow-sky-100">
                    <TrendingUp className="w-6 h-6" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-slate-400">Avg Intake</p>
                    <p className="text-xl font-bold text-slate-900">{formatValue(stats.averageIntake)}</p>
                  </div>
                </div>

                {/* Metric 4 */}
                <div className="flex items-center gap-4 p-3 hover:bg-slate-50 rounded-2xl transition-all">
                  <div className="w-12 h-12 bg-indigo-50 rounded-2xl flex items-center justify-center text-indigo-500 shadow-sm shadow-indigo-100">
                    <Award className="w-6 h-6" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-slate-400">Targets Achieved</p>
                    <p className="text-xl font-bold text-slate-900">{stats.goalsAchieved} Times</p>
                  </div>
                </div>
              </div>
            </div>

            {/* Badges Drawer */}
            <div className="mt-8 pt-6 border-t border-slate-100">
              <div className="flex items-center justify-between mb-4">
                <h4 className="text-xs font-black uppercase tracking-wider text-slate-400">Badges Unlocks</h4>
                <span className="text-[10px] font-extrabold text-sky-500 tracking-wider">
                  {badges.filter(b => b.unlockedAt).length}/{badges.length}
                </span>
              </div>
              <div className="grid grid-cols-4 gap-2">
                {badges.map((badge) => {
                  const isUnlocked = !!badge.unlockedAt;
                  return (
                    <div 
                      key={badge.id}
                      title={`${badge.title}: ${badge.description}`}
                      className={`aspect-square rounded-2xl flex flex-col items-center justify-center relative cursor-help transition-all ${
                        isUnlocked 
                          ? 'bg-sky-500 text-white shadow-md shadow-sky-100 scale-105' 
                          : 'bg-slate-50 text-slate-300 border border-dashed border-slate-200'
                      }`}
                    >
                      {badge.id === 'first_sip' && <Droplet className={`w-5 h-5 ${isUnlocked ? 'fill-current' : ''}`} />}
                      {badge.id === 'goal_getter' && <Trophy className="w-5 h-5" />}
                      {badge.id === 'streak_7' && <Flame className={`w-5 h-5 ${isUnlocked ? 'fill-current' : ''}`} />}
                      {badge.id === 'streak_30' && <Award className="w-5 h-5" />}
                      
                      {isUnlocked && (
                        <div className="absolute -bottom-1 -right-1 bg-emerald-500 text-white rounded-full p-0.5 border border-white">
                          <Check className="w-2 h-2 stroke-[4]" />
                        </div>
                      )}
                    </div>
                  );
                })}
              </div>
            </div>
          </div>
        </section>

        {/* Center Column: Phone Simulation (Interactive App UI) */}
        <section id="phone-container" className="col-span-12 md:col-span-6 lg:col-span-5 flex items-center justify-center">
          <div className="w-[340px] h-[670px] bg-white rounded-[48px] shadow-2xl border-[10px] border-slate-900 overflow-hidden relative flex flex-col justify-between transition-all duration-300">
            
            {/* Dark Mode toggle simulation inside telephone block */}
            <div className={`flex-1 flex flex-col justify-between h-full ${settings.isDarkMode ? 'bg-[#0F172A] text-slate-100' : 'bg-white text-slate-800'}`}>
              
              {/* iPhone simulated Top Speaker Slot & Status Bar */}
              <div className={`h-11 px-8 pt-3 flex justify-between items-center text-[11px] font-black tracking-tight tracking-widest ${settings.isDarkMode ? 'text-slate-400' : 'text-slate-400'}`}>
                <span>{simulatedTime}</span>
                <div className="w-20 h-4 bg-black rounded-full absolute left-1/2 transform -translate-x-1/2 top-2 flex items-center justify-center">
                  <div className="w-3 h-3 bg-slate-900 rounded-full border border-slate-800"></div>
                </div>
                <div className="flex gap-1.5 items-center">
                  <span>ML</span>
                  <div className={`w-4 h-2.5 rounded-[2px] border relative ${settings.isDarkMode ? 'border-slate-500' : 'border-slate-300'}`}>
                    <div className="absolute top-0.5 left-0.5 h-1 bg-green-500 rounded-[1px]" style={{ width: '80%' }}></div>
                  </div>
                </div>
              </div>

              {/* Multi-Screen conditional loading depending on Phone Tab Bar selected */}
              <div className="flex-1 px-6 py-2 overflow-y-auto custom-scrollbar flex flex-col justify-between">
                
                {/* 1. App Home Screen */}
                {activeTab === 'home' && (
                  <div className="flex-1 flex flex-col justify-between">
                    <div>
                      <div className="flex items-center justify-between mb-1">
                        <h1 className="text-2xl font-black tracking-tight leading-tight">Hello, Alex!</h1>
                        <span className="text-xl">✨</span>
                      </div>
                      <p className={`text-xs font-semibold ${settings.isDarkMode ? 'text-slate-400' : 'text-slate-400'} mb-6`}>
                        Stay hydrated, stay fresh.
                      </p>

                      {/* Progress Circle Container */}
                      <div className="relative w-52 h-52 mx-auto flex items-center justify-center my-4">
                        <svg className="w-full h-full -rotate-90">
                          <circle 
                            cx="104" 
                            cy="104" 
                            r="88" 
                            stroke={settings.isDarkMode ? "#1e293b" : "#F1F5F9"} 
                            strokeWidth="14" 
                            fill="none" 
                          />
                          <circle 
                            cx="104" 
                            cy="104" 
                            r="88" 
                            stroke="#0EA5E9" 
                            strokeWidth="14" 
                            fill="none" 
                            strokeDasharray={552} 
                            strokeDashoffset={552 - (552 * Math.min(getTodayTotal() / settings.dailyGoal, 1))} 
                            strokeLinecap="round" 
                            className="transition-all duration-700 ease-out"
                          />
                        </svg>
                        
                        <div className="absolute flex flex-col items-center text-center">
                          <Droplet className="w-7 h-7 text-sky-500 fill-current mb-1 animate-pulse" />
                          <span className="text-3xl font-black tracking-tight block">
                            {getTodayTotal()}
                          </span>
                          <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest block">
                            of {settings.dailyGoal} ml
                          </span>
                          <span className="text-sky-500 font-extrabold text-sm mt-1">{getPercentageString()}</span>
                        </div>
                      </div>

                      {/* Daily Quote Box */}
                      <div className={`p-3 rounded-2xl text-center text-xs italic ${settings.isDarkMode ? 'bg-slate-800 text-slate-300' : 'bg-slate-50 text-slate-600'} border ${settings.isDarkMode ? 'border-slate-700' : 'border-slate-100'} mb-4 duration-300`}>
                        "{activeQuote}"
                      </div>
                    </div>

                    {/* Quick Add Grid */}
                    <div>
                      <h3 className="text-[11px] font-black uppercase tracking-wider text-slate-400 mb-3">Quick Register logs</h3>
                      <div className="grid grid-cols-2 gap-2 mb-2">
                        <button 
                          onClick={() => addWater(100)} 
                          className={`p-3 rounded-xl flex flex-col items-center gap-0.5 border active:scale-95 transition-transform ${
                            settings.isDarkMode 
                              ? 'bg-slate-800 border-slate-700 hover:bg-slate-700 text-slate-200' 
                              : 'bg-sky-50/50 border-sky-100 hover:bg-sky-100 text-sky-900'
                          }`}
                        >
                          <span className="text-[9px] font-extrabold tracking-wide uppercase opacity-75">Small</span>
                          <span className="text-xs font-black">100 ml</span>
                        </button>
                        <button 
                          onClick={() => addWater(250)}
                          className={`p-3 rounded-xl flex flex-col items-center gap-0.5 border active:scale-95 transition-transform ${
                            settings.isDarkMode 
                              ? 'bg-slate-800 border-slate-700 hover:bg-slate-700 text-slate-200' 
                              : 'bg-sky-50/50 border-sky-100 hover:bg-sky-100 text-sky-900'
                          }`}
                        >
                          <span className="text-[9px] font-extrabold tracking-wide uppercase opacity-75">Glass</span>
                          <span className="text-xs font-black">250 ml</span>
                        </button>
                        <button 
                          onClick={() => addWater(500)}
                          className="p-3 bg-sky-500 hover:bg-sky-600 text-white rounded-xl flex flex-col items-center gap-0.5 shadow-md shadow-sky-100 active:scale-95 transition-transform"
                        >
                          <span className="text-[9px] font-extrabold tracking-wide uppercase opacity-75">Bottle</span>
                          <span className="text-xs font-black">500 ml</span>
                        </button>
                        <button 
                          onClick={() => addWater(750)}
                          className={`p-3 rounded-xl flex flex-col items-center gap-0.5 border active:scale-95 transition-transform ${
                            settings.isDarkMode 
                              ? 'bg-slate-800 border-slate-700 hover:bg-slate-700 text-slate-200' 
                              : 'bg-sky-50/50 border-sky-100 hover:bg-sky-100 text-sky-900'
                          }`}
                        >
                          <span className="text-[9px] font-extrabold tracking-wide uppercase opacity-75">Large Sip</span>
                          <span className="text-xs font-black">750 ml</span>
                        </button>
                      </div>

                      {/* Custom Input */}
                      <form onSubmit={handleCustomAdd} className="flex gap-2 items-center mb-1">
                        <input 
                          type="number" 
                          placeholder="Custom ml (e.g. 350)"
                          value={customAmount}
                          onChange={(e) => setCustomAmount(e.target.value)}
                          min="1"
                          max="9999"
                          className={`flex-1 px-3 py-2 text-xs rounded-xl border ${
                            settings.isDarkMode 
                              ? 'bg-slate-800 border-slate-700 text-white focus:border-sky-500' 
                              : 'bg-slate-50 border-slate-200 focus:border-sky-500 focus:bg-white'
                          } outline-none`}
                        />
                        <button 
                          type="submit" 
                          className="px-3 py-2 bg-slate-900 hover:bg-slate-800 text-white rounded-xl text-xs font-bold"
                        >
                          Add
                        </button>
                      </form>
                    </div>
                  </div>
                )}

                {/* 2. History Sheet Screen */}
                {activeTab === 'history' && (
                  <div className="flex-1 flex flex-col">
                    <div className="mb-4">
                      <h2 className="text-lg font-black leading-tight">Hydration Log History</h2>
                      <p className="text-[11px] text-slate-400 font-semibold mb-3">Logs of standard registered amounts</p>
                    </div>

                    <div className={`p-4 rounded-3xl ${settings.isDarkMode ? 'bg-slate-800' : 'bg-slate-50'} border-slate-100 mb-4`}>
                      <div className="flex items-center justify-between mb-2">
                        <span className="text-xs font-black text-slate-400 uppercase tracking-widest">Today Logs</span>
                        <button 
                          onClick={resetTodayLog}
                          title="Simulate day clearance"
                          className="text-[10px] text-sky-500 font-extrabold flex items-center gap-1"
                        >
                          <RefreshCw className="w-2.5 h-2.5" /> Reset Today
                        </button>
                      </div>

                      {/* Filter logs of today only */}
                      <div className="max-h-56 overflow-y-auto space-y-2 pr-1 custom-scrollbar">
                        {logs.filter(l => l.timestamp.split('T')[0] === todayString).length === 0 ? (
                          <p className="text-slate-400 text-xs italic py-4 text-center">No sips recorded today yet.</p>
                        ) : (
                          logs
                            .filter(l => l.timestamp.split('T')[0] === todayString)
                            .map((log) => {
                              const time = new Date(log.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
                              return (
                                <div 
                                  key={log.id} 
                                  className={`p-3 rounded-xl flex items-center justify-between gap-2 border ${
                                    settings.isDarkMode ? 'bg-slate-950 border-slate-700' : 'bg-white border-slate-100'
                                  }`}
                                >
                                  <div className="flex items-center gap-2">
                                    <div className="w-2 h-2 bg-sky-500 rounded-full animate-ping"></div>
                                    <span className="text-xs font-bold">{formatValue(log.amount)}</span>
                                  </div>
                                  <div className="flex items-center gap-2">
                                    <span className="text-[10px] text-slate-400 font-medium">{time}</span>
                                    <button 
                                      onClick={() => deleteLog(log.id)}
                                      className="text-red-400 hover:text-red-500 hover:bg-red-50 p-1 rounded-md transition-all"
                                    >
                                      <Trash2 className="w-3.5 h-3.5" />
                                    </button>
                                  </div>
                                </div>
                              );
                            })
                        )}
                      </div>
                    </div>

                    <div className="flex-1 flex flex-col">
                      <span className="text-xs font-black text-slate-400 uppercase tracking-widest mb-2 block">Monthly Calendar Outline</span>
                      <div className="grid grid-cols-7 gap-1 text-center bg-slate-900/5 p-2 rounded-2xl text-[10px] font-bold">
                        <span>M</span><span>T</span><span>W</span><span>T</span><span>F</span><span>S</span><span>S</span>
                        {/* 28 simulated calendar cells */}
                        {Array.from({ length: 28 }).map((_, i) => {
                          const achieved = i % 4 !== 0; // Simulate achieved days visually
                          return (
                            <div 
                              key={i} 
                              className={`aspect-square rounded-md flex items-center justify-center text-[9px] ${
                                achieved 
                                  ? 'bg-sky-500 text-white font-black' 
                                  : 'bg-slate-200 text-slate-600'
                              }`}
                            >
                              {i + 1}
                            </div>
                          );
                        })}
                      </div>
                    </div>
                  </div>
                )}

                {/* 3. Statistics Screen */}
                {activeTab === 'statistics' && (
                  <div className="flex-1 flex flex-col justify-between">
                    <div>
                      <h2 className="text-lg font-black leading-tight mb-1">Hydration Analytics</h2>
                      <p className="text-[11px] text-slate-400 font-semibold mb-4">Averages based on local logs</p>
                    </div>

                    <div className="space-y-4">
                      {/* Live Data Charts (Pure HTML + state variables based) */}
                      <div className="bg-slate-50/50 p-4 rounded-3xl border border-slate-100">
                        <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-3 block">7-Day Real Performance</span>
                        
                        <div className="flex items-end justify-between h-28 px-1">
                          {weeklyData.map((day, dIdx) => (
                            <div key={dIdx} className="flex flex-col items-center gap-1.5 flex-1 select-none">
                              <div className="relative w-5 h-20 bg-slate-100 rounded-full overflow-hidden" title={`${day.amount} ml logged`}>
                                <div 
                                  className="absolute bottom-0 w-full bg-sky-500 rounded-full transition-all duration-500"
                                  style={{ height: `${day.pct}%` }}
                                ></div>
                              </div>
                              <span className="text-[9px] font-bold text-slate-400">{day.name}</span>
                            </div>
                          ))}
                        </div>
                      </div>

                      {/* Extra metrics card */}
                      <div className="grid grid-cols-2 gap-3">
                        <div className={`p-4 rounded-2xl ${settings.isDarkMode ? 'bg-slate-800' : 'bg-indigo-900'} text-white`}>
                          <p className="text-[9px] font-black tracking-widest uppercase opacity-75">Daily Avg</p>
                          <p className="text-xl font-bold mt-1">{formatValue(stats.averageIntake)}</p>
                        </div>
                        <div className={`p-4 rounded-2xl ${settings.isDarkMode ? 'bg-slate-800' : 'bg-sky-500'} text-white`}>
                          <p className="text-[9px] font-black tracking-widest uppercase opacity-75">Goal Rate</p>
                          <p className="text-xl font-bold mt-1">94% Good</p>
                        </div>
                      </div>
                    </div>

                    <div className={`mt-4 p-4 rounded-2xl ${settings.isDarkMode ? 'bg-slate-800 text-slate-300' : 'bg-slate-50 text-slate-700'} text-xs leading-relaxed`}>
                      <span className="font-extrabold text-sky-500 block mb-1">💡 SMART SUGGESTION:</span>
                      Keep logging with the custom amount tool. Drink small sips to avoid cellular flush!
                    </div>
                  </div>
                )}

                {/* 4. Settings Screen */}
                {activeTab === 'settings' && (
                  <form onSubmit={(e) => e.preventDefault()} className="flex-1 flex flex-col justify-between">
                    <div>
                      <h2 className="text-lg font-black leading-tight mb-1">Tracker Settings</h2>
                      <p className="text-[11px] text-slate-400 font-semibold mb-4">Device local variables</p>

                      <div className="space-y-4">
                        
                        {/* Option 1: Daily Goal */}
                        <div>
                          <label className="text-[10px] font-black text-slate-400 uppercase tracking-wider mb-1 block">Target hydration goal (ml)</label>
                          <div className="flex gap-2">
                            <input 
                              type="number"
                              value={customGoalInput}
                              onChange={(e) => setCustomGoalInput(e.target.value)}
                              className={`flex-1 px-3 py-2 text-xs rounded-xl border ${
                                settings.isDarkMode 
                                  ? 'bg-slate-800 border-slate-700 text-white' 
                                  : 'bg-slate-50 border-slate-200'
                              } outline-none`}
                            />
                            <button 
                              onClick={handleUpdateGoal}
                              className="px-4 py-2 bg-sky-500 hover:bg-sky-600 text-white rounded-xl text-xs font-bold"
                            >
                              Save
                            </button>
                          </div>
                        </div>

                        {/* Option 2: Units choice */}
                        <div>
                          <label className="text-[10px] font-black text-slate-400 uppercase tracking-wider mb-2 block">Capacity Units Mode</label>
                          <div className="grid grid-cols-2 gap-2">
                            <button
                              type="button"
                              onClick={() => setSettings(prev => ({ ...prev, units: 'ml' }))}
                              className={`py-2 text-xs font-bold rounded-xl border ${
                                settings.units === 'ml' 
                                  ? 'bg-sky-500 border-sky-500 text-white shadow-md' 
                                  : (settings.isDarkMode ? 'bg-slate-800 border-slate-700 text-slate-300' : 'bg-slate-50 border-slate-200')
                              }`}
                            >
                              Milliliters (ml)
                            </button>
                            <button
                              type="button"
                              onClick={() => setSettings(prev => ({ ...prev, units: 'L' }))}
                              className={`py-2 text-xs font-bold rounded-xl border ${
                                settings.units === 'L' 
                                  ? 'bg-sky-500 border-sky-500 text-white shadow-md' 
                                  : (settings.isDarkMode ? 'bg-slate-800 border-slate-700 text-slate-300' : 'bg-slate-50 border-slate-200')
                              }`}
                            >
                              Liters (L)
                            </button>
                          </div>
                        </div>

                        {/* Option 3: Local notifications */}
                        <div className="flex items-center justify-between py-2 border-t border-slate-100 mt-2">
                          <div>
                            <span className="text-xs font-black block">Local Reminders</span>
                            <span className="text-[9px] text-slate-400 font-bold block">Notify every hour periodically</span>
                          </div>
                          <button
                            type="button"
                            onClick={() => {
                              const nextVal = !settings.notificationsEnabled;
                              setSettings(prev => ({ ...prev, notificationsEnabled: nextVal }));
                              triggerNotification(
                                nextVal ? "Reminders Enabled! 🔔" : "Reminders Muted 🔇",
                                nextVal ? "You will receive notification popups inside WaterFlow." : "Periodic reminders disabled."
                              );
                            }}
                            className={`w-10 h-6 rounded-full relative transition-colors ${
                              settings.notificationsEnabled ? 'bg-sky-500' : 'bg-slate-300'
                            }`}
                          >
                            <div className={`w-4 h-4 rounded-full bg-white absolute top-1 transition-all ${
                              settings.notificationsEnabled ? 'left-5' : 'left-1'
                            }`}></div>
                          </button>
                        </div>

                        {/* Option 4: Simulated Dark Mode */}
                        <div className="flex items-center justify-between py-2 border-t border-slate-100">
                          <div>
                            <span className="text-xs font-black block">App Dark Canvas</span>
                            <span className="text-[9px] text-slate-400 font-bold block">Switch simulated phone display</span>
                          </div>
                          <button
                            type="button"
                            onClick={() => setSettings(prev => ({ ...prev, isDarkMode: !prev.isDarkMode }))}
                            className={`p-2 rounded-xl border ${
                              settings.isDarkMode ? 'bg-slate-800 border-slate-700 text-amber-400' : 'bg-slate-50 border-slate-200 text-slate-600'
                            }`}
                          >
                            {settings.isDarkMode ? <Sun className="w-4 h-4" /> : <Moon className="w-4 h-4" />}
                          </button>
                        </div>
                      </div>
                    </div>

                    <div className="text-[9px] text-slate-400 text-center font-bold">
                      WaterFlow v1.0.0 (SQLite/Riverpod Mobile Simulation)
                    </div>
                  </form>
                )}
              </div>

              {/* Simulated iPhone Home Indicator / Bottom Tab bar */}
              <div className={`h-16 border-t ${settings.isDarkMode ? 'bg-[#151D30] border-slate-800' : 'bg-white border-slate-50'} flex items-center justify-around px-4 static bottom-0 z-10 shrink-0`}>
                <button 
                  onClick={() => setActiveTab('home')}
                  className={`flex flex-col items-center gap-1 cursor-pointer ${activeTab === 'home' ? 'text-sky-500 scale-105 font-black' : 'text-slate-300'}`}
                >
                  <Droplet className={`w-5 h-5 ${activeTab === 'home' ? 'fill-current' : ''}`} />
                  <span className="text-[8px] font-black uppercase tracking-wider">Tracker</span>
                </button>
                
                <button 
                  onClick={() => setActiveTab('history')}
                  className={`flex flex-col items-center gap-1 cursor-pointer ${activeTab === 'history' ? 'text-sky-500 scale-105 font-black' : 'text-slate-300'}`}
                >
                  <Calendar className="w-5 h-5" />
                  <span className="text-[8px] font-black uppercase tracking-wider">Logs</span>
                </button>
                
                <button 
                  onClick={() => setActiveTab('statistics')}
                  className={`flex flex-col items-center gap-1 cursor-pointer ${activeTab === 'statistics' ? 'text-sky-500 scale-105 font-black' : 'text-slate-300'}`}
                >
                  <TrendingUp className="w-5 h-5" />
                  <span className="text-[8px] font-black uppercase tracking-wider">Analytics</span>
                </button>
                
                <button 
                  onClick={() => setActiveTab('settings')}
                  className={`flex flex-col items-center gap-1 cursor-pointer ${activeTab === 'settings' ? 'text-sky-500 scale-105 font-black' : 'text-slate-300'}`}
                >
                  <Settings className="w-5 h-5" />
                  <span className="text-[8px] font-black uppercase tracking-wider">Settings</span>
                </button>
              </div>

            </div>
          </div>
        </section>

        {/* Right Column: Weekly Progress & Recent Logs */}
        <section id="insights-panel" className="col-span-12 lg:col-span-4 flex flex-col gap-6">
          <div className="bg-white p-6 rounded-[32px] shadow-sm border border-slate-100 flex-1 flex flex-col justify-between">
            <div>
              <h3 className="text-xs font-black uppercase tracking-wider text-slate-400 mb-4">Tactile Weekly Fluid Levels</h3>
              
              {/* Custom Liquid Progress visual column chart to represent 7-days hydration with fluid filling animation */}
              <div className="flex items-end justify-between h-36 px-2 mb-6">
                {weeklyData.map((day, ix) => (
                  <div key={ix} className="flex flex-col items-center gap-1">
                    <div className="w-8 h-24 bg-sky-100/50 hover:bg-sky-100 rounded-full relative overflow-hidden shadow-inner cursor-pointer" title={`${day.amount} ml logged`}>
                      <div 
                        className="absolute bottom-0 w-full bg-gradient-to-t from-sky-600 to-sky-400 rounded-full transition-all duration-1000 ease-out"
                        style={{ height: `${day.pct}%` }}
                      >
                        <div className="absolute top-0 w-full h-1 bg-white/35 blur-[1px]"></div>
                      </div>
                    </div>
                    <span className="text-[9px] font-extrabold text-slate-400">{day.name}</span>
                  </div>
                ))}
              </div>

              <h3 className="text-xs font-black uppercase tracking-wider text-slate-400 mb-3">Live Log Feed</h3>
              
              {/* Live Log History list */}
              <div className="space-y-2 max-h-48 overflow-y-auto pr-1 custom-scrollbar">
                {logs.slice(0, 4).map((log, i) => {
                  const logDate = new Date(log.timestamp);
                  const isTodayLog = log.timestamp.split('T')[0] === todayString;
                  const dateStr = isTodayLog ? "Today" : logDate.toLocaleDateString([], { month: 'short', day: 'numeric' });
                  const timeStr = logDate.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });

                  return (
                    <div key={log.id || i} className="p-3 bg-slate-50 hover:bg-slate-100/80 rounded-2xl flex justify-between items-center transition-all">
                      <div className="flex items-center gap-3">
                        <div className="w-2.5 h-2.5 bg-sky-500 rounded-full"></div>
                        <div className="flex flex-col">
                          <span className="text-xs font-bold text-slate-800">Logged hydration sip</span>
                          <span className="text-[9px] text-slate-400 font-semibold">{dateStr} • {timeStr}</span>
                        </div>
                      </div>
                      <span className="text-xs font-black text-slate-600">+{formatValue(log.amount)}</span>
                    </div>
                  );
                })}
              </div>
            </div>

            {/* Phone Tester QR Card */}
            <div className="mt-4 p-5 bg-slate-900 text-white rounded-[24px] relative overflow-hidden shadow-xl border border-slate-700/50">
              <div className="relative z-10 flex items-start gap-3">
                <div className="flex-1">
                  <span className="text-[10px] font-black uppercase tracking-wider text-sky-400 mb-1 block">Live Phone Sync</span>
                  <h4 className="text-xs font-black text-white mb-2">Test Live on your Phone</h4>
                  <p className="text-[10px] text-slate-300 leading-relaxed font-semibold">
                    Scan with your phone's camera to immediately run this responsive web application live on your device!
                  </p>
                </div>
                <div className="shrink-0 bg-white p-2 rounded-2xl shadow-md flex flex-col items-center justify-center min-w-[106px] min-h-[114px]">
                  {qrCodeDataUrl ? (
                    <img 
                      src={qrCodeDataUrl} 
                      alt="QR Code to test on mobile"
                      className="w-[90px] h-[90px] object-contain flex shrink-0"
                    />
                  ) : (
                    <div className="w-[90px] h-[90px] flex items-center justify-center text-slate-400">
                      <RefreshCw className="w-5 h-5 animate-spin" />
                    </div>
                  )}
                  <span className="text-[8px] font-mono font-black text-slate-800 mt-1 uppercase tracking-widest">Scan Me</span>
                </div>
              </div>
            </div>

            {/* Indigo beautiful Callout Tip box */}
            <div className="mt-4 p-5 bg-indigo-950 text-white rounded-[24px] relative overflow-hidden shadow-lg shadow-indigo-100 shrink-0">
              <div className="relative z-10">
                <span className="text-[10px] font-black uppercase tracking-wider text-sky-400 mb-1 block">Pro Wellness Tip</span>
                <p className="text-[11px] leading-relaxed font-semibold italic text-slate-100">
                  "Drinking water before meals accelerates metabolic functions, stimulates digestive tracking, and maximizes cognitive focus!"
                </p>
              </div>
              <div className="absolute -right-4 -bottom-4 w-20 h-20 bg-sky-500 opacity-10 rounded-full"></div>
            </div>
          </div>
        </section>

      </main>

      {/* Sliding Dialog overlay for Flutter Code Export */}
      {showFlutterSource && (
        <div className="fixed inset-0 bg-slate-900/60 z-50 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="w-full max-w-4xl bg-white rounded-3xl overflow-hidden shadow-2xl flex flex-col h-[85vh]">
            
            {/* Modal Header */}
            <div className="bg-slate-900 px-6 py-4 flex items-center justify-between text-white shrink-0">
              <div className="flex items-center gap-3">
                <div className="p-2 bg-sky-500 rounded-lg">
                  <Smartphone className="w-6 h-6 text-white" />
                </div>
                <div>
                  <h3 className="text-lg font-black leading-tight">Complete Flutter Clean Architecture Code</h3>
                  <p className="text-[11px] text-slate-400 font-semibold">Ready to copy and run locally. Offline SQL db + Riverpod included!</p>
                </div>
              </div>
              <button 
                onClick={() => setShowFlutterSource(false)}
                className="p-1 px-3 bg-slate-800 hover:bg-slate-700 text-xs font-black rounded-lg cursor-pointer"
              >
                ✕ Close
              </button>
            </div>

            {/* Split Explorer layout */}
            <div className="flex-1 flex overflow-hidden">
              
              {/* Left Explorer file selector */}
              <div className="w-1/4 bg-slate-50 border-r border-slate-200 p-4 overflow-y-auto space-y-2">
                <span className="text-[10px] font-black text-slate-400 uppercase tracking-wider block mb-2 px-1">File Structure</span>
                
                {flutterFiles.map((file, idx) => {
                  const isSelected = file.name === selectedFlutterFile.name;
                  return (
                    <button
                      key={idx}
                      onClick={() => setSelectedFlutterFile(file)}
                      className={`w-full text-left p-2.5 rounded-xl text-xs font-bold transition-all flex items-center justify-between cursor-pointer ${
                        isSelected 
                          ? 'bg-sky-500 text-white shadow-md' 
                          : 'text-slate-700 hover:bg-slate-200'
                      }`}
                    >
                      <div className="flex items-center gap-2 truncate">
                        <FileText className="w-3.5 h-3.5 shrink-0" />
                        <span className="truncate">{file.name}</span>
                      </div>
                      <span className={`text-[9px] px-1.5 py-0.5 rounded ${isSelected ? 'bg-sky-600' : 'bg-slate-200 text-slate-500'}`}>
                        {file.language}
                      </span>
                    </button>
                  );
                })}

                <div className="pt-4 border-t border-slate-200 text-[10px] text-slate-400 space-y-2">
                  <span className="font-extrabold block text-slate-500 uppercase px-1">Dependencies needed</span>
                  <div className="bg-slate-100 p-2 rounded-lg font-mono leading-relaxed">
                    - flutter_riverpod<br/>- sqflite<br/>- shared_preferences<br/>- flutter_local_notifications
                  </div>
                </div>
              </div>

              {/* Right Code Display */}
              <div className="flex-1 bg-slate-950 p-6 flex flex-col justify-between overflow-hidden">
                <div className="flex items-center justify-between border-b border-slate-800 pb-3 shrink-0">
                  <div className="flex items-center gap-2">
                    <span className="text-xs font-extrabold text-[#7DD3FC] px-2 py-1 bg-slate-900 rounded-md select-none font-mono">
                      {selectedFlutterFile.path}
                    </span>
                  </div>
                  <button
                    onClick={() => copyCodeToClipboard(selectedFlutterFile.code, 99)}
                    className="px-4 py-1.5 bg-slate-800 hover:bg-slate-700 text-[#7DD3FC] rounded-lg text-xs font-bold transition-all flex items-center gap-1 cursor-pointer"
                  >
                    <span>{copiedIndex === 99 ? '✓ Copied!' : 'Copy Code'}</span>
                  </button>
                </div>

                {/* Preformatted code snippet box */}
                <div className="flex-1 overflow-auto mt-4 font-mono text-[11px] leading-relaxed text-slate-300 p-4 bg-slate-900 rounded-xl">
                  <pre>{selectedFlutterFile.code}</pre>
                </div>
              </div>

            </div>

            {/* Footer advice */}
            <div className="bg-slate-50 px-6 py-3 border-t border-slate-200 flex justify-between items-center text-xs text-slate-500 shrink-0">
              <span className="font-bold flex items-center gap-1.5">
                <CheckCircle2 className="w-4 h-4 text-emerald-500" />
                This code fits clean-architecture guidelines requested with state notifier & offline SQFlite.
              </span>
              <a 
                href="/FLUTTER_PROJECT.md" 
                target="_blank" 
                className="text-sky-500 font-extrabold hover:underline"
              >
                View FLUTTER_PROJECT.md Guide
              </a>
            </div>

          </div>
        </div>
      )}

      {/* Sliding Dialog overlay for QR Code Live Tester */}
      {showQRCodeModal && (
        <div className="fixed inset-0 bg-slate-900/60 z-50 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="w-full max-w-md bg-white rounded-3xl overflow-hidden shadow-2xl flex flex-col relative transition-all duration-300">
            {/* Modal Header */}
            <div className="bg-slate-900 px-6 py-4 flex items-center justify-between text-white">
              <div className="flex items-center gap-3">
                <div className="p-2 bg-sky-500 rounded-lg">
                  <Smartphone className="w-6 h-6 text-white" />
                </div>
                <div>
                  <h3 className="text-lg font-black leading-tight">Live Test on your Phone</h3>
                  <p className="text-[11px] text-slate-400 font-semibold">Instant mobile test view</p>
                </div>
              </div>
              <button 
                onClick={() => setShowQRCodeModal(false)}
                className="p-1.5 bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-white rounded-lg text-xs font-bold transition-all cursor-pointer"
              >
                ✕ Close
              </button>
            </div>

            {/* Modal Body */}
            <div className="p-6 text-center flex flex-col items-center">
              <p className="text-xs text-slate-500 font-semibold leading-relaxed mb-6">
                Scan this QR code with your mobile telephone's camera to run and operate the WaterFlow application live.
              </p>

              {/* QR Code Container */}
              <div className="bg-slate-50 p-6 rounded-3xl border border-slate-200 shadow-inner flex flex-col items-center justify-center mb-6">
                <div className="bg-white p-4 rounded-2xl shadow-md border border-slate-200 min-w-[196px] min-h-[196px] flex items-center justify-center">
                  {qrCodeDataUrl ? (
                    <img 
                      src={qrCodeDataUrl} 
                      alt="Phone QR Code" 
                      className="w-[180px] h-[180px] object-contain"
                    />
                  ) : (
                    <div className="w-[180px] h-[180px] flex items-center justify-center text-slate-400">
                      <RefreshCw className="w-10 h-10 animate-spin" />
                    </div>
                  )}
                </div>
                <div className="text-[10px] font-mono font-black text-slate-500 mt-3 uppercase tracking-widest">
                  Scan QR with Camera
                </div>
              </div>

              {/* Instructions list */}
              <div className="w-full text-left bg-slate-50 p-4 rounded-2xl mb-6 space-y-2.5">
                <div className="flex items-start gap-2.5">
                  <div className="w-5 h-5 rounded-full bg-sky-100 text-sky-600 font-black text-[10px] flex items-center justify-center shrink-0 mt-0.5">1</div>
                  <p className="text-xs text-slate-600 font-semibold leading-normal">Open the default <strong>Camera App</strong> on your iPhone or Android phone.</p>
                </div>
                <div className="flex items-start gap-2.5">
                  <div className="w-5 h-5 rounded-full bg-sky-100 text-sky-600 font-black text-[10px] flex items-center justify-center shrink-0 mt-0.5">2</div>
                  <p className="text-xs text-slate-600 font-semibold leading-normal">Aim your phone camera at the QR code displayed above.</p>
                </div>
                <div className="flex items-start gap-2.5">
                  <div className="w-5 h-5 rounded-full bg-sky-100 text-sky-600 font-black text-[10px] flex items-center justify-center shrink-0 mt-0.5">3</div>
                  <p className="text-xs text-slate-600 font-semibold leading-normal">Tap the web suggestion banner that pops up on your mobile screen!</p>
                </div>
              </div>

              {/* Copy Direct URL option */}
              <div className="w-full text-left space-y-1.5">
                <span className="text-[10px] font-black uppercase text-slate-400 tracking-wider">Direct Access Link</span>
                <div className="flex gap-2">
                  <input 
                    type="text" 
                    readOnly
                    value={typeof window !== 'undefined' ? window.location.href : 'https://ais-dev-iggbwmvszrzdiwlpcopizl-944696869739.europe-west2.run.app'}
                    className="flex-1 px-3 py-2 text-xs bg-slate-50 border border-slate-200 rounded-xl outline-none select-all font-mono"
                  />
                  <button 
                    onClick={() => {
                      navigator.clipboard.writeText(typeof window !== 'undefined' ? window.location.href : 'https://ais-dev-iggbwmvszrzdiwlpcopizl-944696869739.europe-west2.run.app');
                      triggerNotification("Link copied! 📋", "You can paste this address in your mobile browser.");
                    }}
                    className="px-4 py-2 bg-slate-900 hover:bg-slate-800 text-white rounded-xl text-xs font-bold transition-all cursor-pointer whitespace-nowrap"
                  >
                    Copy Link
                  </button>
                </div>
              </div>
            </div>

            {/* Modal Footer */}
            <div className="bg-slate-50 px-6 py-4 border-t border-slate-200 flex justify-end">
              <button 
                onClick={() => setShowQRCodeModal(false)}
                className="px-5 py-2 bg-slate-200 hover:bg-slate-300 text-slate-750 font-bold rounded-xl text-xs transition-all cursor-pointer"
              >
                Done
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Footer credits bar */}
      <footer id="credits-bar" className="bg-white border-t border-slate-200 py-6 text-center text-xs text-slate-400 font-medium shrink-0 mt-8">
        WaterFlow Hydration Assistant • Standard Local Storage (100% Offline Capable) • Clean Architecture Flutter Ready
      </footer>

    </div>
  );
}
