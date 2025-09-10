import React from 'react';
import { TrendingUp, MapPin, Calendar, DollarSign } from 'lucide-react';

const Statistics: React.FC = () => {
  return (
    <div>
      <h1 className="text-3xl font-bold text-black mb-8">Statistiques</h1>
      
      <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center">
            <div className="bg-green-500 p-3 rounded-lg">
              <DollarSign size={24} className="text-white" />
            </div>
            <div className="ml-4">
              <p className="text-gray-600 text-sm">Ventes totales</p>
              <p className="text-2xl font-bold text-black">12,450 TND</p>
              <p className="text-green-600 text-sm">+15% ce mois</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center">
            <div className="bg-blue-500 p-3 rounded-lg">
              <TrendingUp size={24} className="text-white" />
            </div>
            <div className="ml-4">
              <p className="text-gray-600 text-sm">Taux de conversion</p>
              <p className="text-2xl font-bold text-black">3.2%</p>
              <p className="text-blue-600 text-sm">+0.5% ce mois</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center">
            <div className="bg-purple-500 p-3 rounded-lg">
              <Calendar size={24} className="text-white" />
            </div>
            <div className="ml-4">
              <p className="text-gray-600 text-sm">Commandes/jour</p>
              <p className="text-2xl font-bold text-black">8.5</p>
              <p className="text-purple-600 text-sm">Moyenne 7 jours</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center">
            <div className="bg-orange-500 p-3 rounded-lg">
              <MapPin size={24} className="text-white" />
            </div>
            <div className="ml-4">
              <p className="text-gray-600 text-sm">Livraisons réussies</p>
              <p className="text-2xl font-bold text-black">94%</p>
              <p className="text-orange-600 text-sm">Ce mois</p>
            </div>
          </div>
        </div>
      </div>
      
      <div className="grid md:grid-cols-2 gap-6">
        <div className="bg-white rounded-lg shadow-md p-6">
          <h3 className="text-xl font-semibold text-black mb-4">Top gouvernorats</h3>
          <div className="space-y-4">
            {[
              { name: 'Tunis', orders: 45, percentage: 35 },
              { name: 'Sfax', orders: 32, percentage: 25 },
              { name: 'Sousse', orders: 28, percentage: 22 },
              { name: 'Ariana', orders: 23, percentage: 18 }
            ].map((gov, index) => (
              <div key={index} className="flex justify-between items-center">
                <div>
                  <p className="font-medium text-black">{gov.name}</p>
                  <p className="text-gray-600 text-sm">{gov.orders} commandes</p>
                </div>
                <div className="flex items-center space-x-2">
                  <div className="w-20 bg-gray-200 rounded-full h-2">
                    <div 
                      className="bg-black h-2 rounded-full" 
                      style={{ width: `${gov.percentage}%` }}
                    ></div>
                  </div>
                  <span className="text-sm text-gray-600">{gov.percentage}%</span>
                </div>
              </div>
            ))}
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <h3 className="text-xl font-semibold text-black mb-4">Statuts des commandes</h3>
          <div className="space-y-4">
            {[
              { status: 'Livré', count: 89, color: 'bg-green-500' },
              { status: 'En traitement', count: 23, color: 'bg-yellow-500' },
              { status: 'Expédié', count: 15, color: 'bg-blue-500' },
              { status: 'Retour', count: 3, color: 'bg-red-500' }
            ].map((item, index) => (
              <div key={index} className="flex justify-between items-center">
                <div className="flex items-center space-x-3">
                  <div className={`w-4 h-4 rounded-full ${item.color}`}></div>
                  <span className="text-black">{item.status}</span>
                </div>
                <span className="font-semibold text-black">{item.count}</span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Statistics;
