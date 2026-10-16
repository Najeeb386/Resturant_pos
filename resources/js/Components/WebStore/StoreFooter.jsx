import React from 'react';

export default function StoreFooter({ restaurant, website, theme }) {
    return (
        <footer className={`py-8 mt-12 text-center text-xs ${theme.footerBg}`}>
            <div className="max-w-7xl mx-auto px-4 space-y-2">
                <p className="font-bold opacity-90">© {new Date().getFullYear()} {restaurant.name}. Powered by DineDesk POS Platform.</p>
                <p className="text-[11px] opacity-70">All prices subject to store taxes. Online ordering powered by DineDesk SaaS Engine.</p>
            </div>
        </footer>
    );
}
