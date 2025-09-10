import React from 'react';
import { User } from 'lucide-react';
import { Link } from 'react-router-dom';

const Header: React.FC = () => {
  return (
    <header className="bg-gradient-to-r from-black to-gray-800 text-white py-4 px-6">
      <div className="max-w-7xl mx-auto flex justify-between items-center">
        <div className="flex items-center">
          <Link to="/" className="text-2xl font-bold">
            <span className="text-white">BOX</span>
            <span className="text-gray-300">U</span>
          </Link>
        </div>
        
        <Link 
          to="/login" 
          className="flex items-center space-x-2 hover:bg-gray-700 p-2 rounded-lg transition-colors"
        >
          <User size={24} />
          <span className="hidden md:block">Se connecter</span>
        </Link>
      </div>
    </header>
  );
};

export default Header;
