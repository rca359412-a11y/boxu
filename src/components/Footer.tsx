import React from 'react';
import { Link } from 'react-router-dom';

const Footer: React.FC = () => {
  return (
    <footer className="bg-black text-white py-12 px-6">
      <div className="max-w-6xl mx-auto">
        <div className="grid md:grid-cols-4 gap-8">
          <div>
            <h3 className="text-xl font-bold mb-4">
              <span className="text-white">BOX</span>
              <span className="text-gray-400">U</span>
            </h3>
            <p className="text-gray-300">
              La première plateforme de Mystery Box en Tunisie. 
              Découvrez des surprises incroyables !
            </p>
          </div>
          
          <div>
            <h4 className="font-semibold mb-4">Liens utiles</h4>
            <ul className="space-y-2 text-gray-300">
              <li><Link to="#" className="hover:text-white transition-colors">Conditions d&apos;utilisation</Link></li>
              <li><Link to="#" className="hover:text-white transition-colors">Politique de retour</Link></li>
              <li><Link to="#" className="hover:text-white transition-colors">Politique de confidentialité</Link></li>
            </ul>
          </div>
          
          <div>
            <h4 className="font-semibold mb-4">Support</h4>
            <ul className="space-y-2 text-gray-300">
              <li><Link to="#" className="hover:text-white transition-colors">Centre d&apos;aide</Link></li>
              <li><Link to="#" className="hover:text-white transition-colors">Contact</Link></li>
              <li><Link to="#" className="hover:text-white transition-colors">FAQ</Link></li>
            </ul>
          </div>
          
          <div>
            <h4 className="font-semibold mb-4">Contact</h4>
            <div className="text-gray-300 space-y-2">
              <p>Email: support@boxu.tn</p>
              <p>Téléphone: +216 XX XXX XXX</p>
              <p>Disponible 7j/7</p>
            </div>
          </div>
        </div>
        
        <hr className="border-gray-700 my-8" />
        
        <div className="text-center text-gray-400">
          <p>&copy; 2025 Boxu Tunisia. Tous droits réservés.</p>
        </div>
      </div>
    </footer>
  );
};

export default Footer;
