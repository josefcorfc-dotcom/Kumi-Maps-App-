import React from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { ExternalLink, MapPin, X } from 'lucide-react';

interface AboutModalProps {
  isOpen: boolean;
  onClose: () => void;
}

export default function AboutModal({ isOpen, onClose }: AboutModalProps) {
  return (
    <AnimatePresence>
      {isOpen && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center p-4 sm:p-6">
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={onClose}
            className="absolute inset-0 bg-slate-950/60 backdrop-blur-sm"
          />
          
          <motion.div 
            initial={{ opacity: 0, scale: 0.9, y: 20 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.9, y: 20 }}
            className="bg-white dark:bg-slate-900 rounded-3xl shadow-2xl max-w-lg w-full max-h-[90vh] overflow-y-auto border border-slate-100 dark:border-slate-800 relative z-10 custom-scrollbar"
          >
            <button 
              onClick={onClose}
              className="absolute top-4 right-4 p-2 rounded-full hover:bg-slate-100 dark:hover:bg-slate-800 text-slate-400 transition-colors"
            >
              <X className="w-5 h-5" />
            </button>

            <div className="p-8 sm:p-10">
              <div className="flex flex-col items-center text-center mb-8">
                <div className="w-16 h-16 bg-linear-to-br from-indigo-500 to-indigo-600 rounded-2xl flex items-center justify-center mb-4 shadow-xl shadow-indigo-500/20">
                  <MapPin className="w-8 h-8 text-white" />
                </div>
                <h1 className="text-2xl font-black text-slate-900 dark:text-white tracking-tight mb-2">Maps Travel Planner & NeuroBIN</h1>
                <p className="text-indigo-600 dark:text-indigo-400 font-mono text-xs font-bold mb-2">
                  ∞ - n = NeuroBIN { '{' }∞(H = 0.9998) - n(ε = 0.9940) = NeuroBin (∞){ '}' }
                </p>
                <p className="text-slate-500 dark:text-slate-400 text-xs leading-relaxed max-w-sm mx-auto">
                  Powered by <span className="font-bold text-slate-800 dark:text-slate-200">José Francisco Cantoriano Leyva</span> (RFC: <span className="font-mono">CALF8712186T5</span>) | Nodo MX-SQ-3000
                </p>
                <a 
                  href="https://orcid.org/0009-0007-6963-1205" 
                  target="_blank" 
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-1.5 text-indigo-600 dark:text-indigo-400 font-mono text-xs mt-1 hover:underline font-bold"
                >
                  ORCID: 0009-0007-6963-1205
                  <ExternalLink className="w-3 h-3" />
                </a>
              </div>

              <div className="space-y-5">
                {/* APIs Section */}
                <div className="space-y-1">
                  <p className="text-[10px] font-black text-slate-400 dark:text-slate-500 uppercase tracking-[0.2em]">System Architecture & APIs:</p>
                  <ul className="list-disc list-inside space-y-0.5 ml-1 text-xs text-slate-600 dark:text-slate-400">
                    <li>Google Maps JavaScript API & Places UI Kit</li>
                    <li>Kumi-Aleph-Engine v1.0.0 (Neural Defense & Cantor Recursion)</li>
                    <li>GCS Inmutable Bucket: <code className="font-mono text-[11px]">gs://kumi-ghost-alef-g6-000155</code></li>
                  </ul>
                </div>

                {/* Primary Action Card: Maps Demo Key */}
                <div className="relative group">
                  <div className="absolute -inset-0.5 bg-linear-to-r from-indigo-500 to-indigo-400 rounded-2xl blur-sm opacity-20 group-hover:opacity-30 transition duration-500"></div>
                  <div className="relative bg-white dark:bg-slate-800 rounded-2xl p-5 border border-indigo-100 dark:border-indigo-900/30 shadow-sm">
                    <p className="text-xs text-slate-600 dark:text-slate-300 leading-relaxed mb-3">
                      To power the map, you can use a credit-card free <a href="https://developers.google.com/maps/demo-key?utm_source=ai-studio&utm_medium=website&utm_campaign=FY26_Q1_maps-demo-key&utm_content=maps-demo-key_api-key-link" target="_blank" rel="noopener noreferrer" className="font-black text-indigo-600 dark:text-indigo-400 hover:underline">Maps Demo Key</a>.
                    </p>

                    <a
                      href="https://developers.google.com/maps/demo-key?utm_source=ai-studio&utm_medium=website&utm_campaign=FY26_Q1_maps-demo-key&utm_content=maps-demo-key_api-key-link" 
                      target="_blank"
                      rel="noopener noreferrer"
                      className="flex items-center justify-center gap-2 w-full bg-indigo-600 hover:bg-indigo-700 text-white font-black py-3 rounded-xl transition-all shadow-lg shadow-indigo-500/20 active:scale-[0.98] text-xs"
                    >
                      Get a demo key
                      <ExternalLink className="w-3.5 h-3.5" />
                    </a>
                  </div>
                </div>

                <div className="pt-1">
                  <button
                    onClick={onClose}
                    className="w-full bg-slate-900 dark:bg-white text-white dark:text-slate-900 font-black py-3.5 rounded-2xl transition-all hover:bg-slate-800 dark:hover:bg-slate-100 active:scale-[0.98] text-base tracking-tight shadow-xl"
                  >
                    Start exploring
                  </button>
                </div>
              </div>
            </div>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}
