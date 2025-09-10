import React, { useState, useEffect } from 'react';
import { Save, Package, Truck, DollarSign, Loader2, AlertCircle } from 'lucide-react';
import { supabase, Product } from '../../lib/supabase';

const Settings: React.FC = () => {
  const [product, setProduct] = useState<Product | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [message, setMessage] = useState<{ type: 'success' | 'error'; text: string } | null>(null);

  useEffect(() => {
    fetchProduct();
  }, []);

  const fetchProduct = async () => {
    setLoading(true);
    try {
      const { data, error } = await supabase
        .from('products')
        .select('*')
        .eq('is_active', true)
        .single();
      if (error) throw error;
      setProduct(data);
    } catch (error) {
      console.error('Error fetching product settings:', error);
      setMessage({ type: 'error', text: 'Erreur lors du chargement des paramètres.' });
    } finally {
      setLoading(false);
    }
  };

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    if (!product) return;
    const { name, value } = e.target;
    setProduct({
      ...product,
      [name]: name === 'price' || name === 'shipping_price' ? parseFloat(value) : value
    });
  };

  const handleSave = async () => {
    if (!product) return;
    setSaving(true);
    setMessage(null);
    try {
      const { error } = await supabase
        .from('products')
        .update({
          name: product.name,
          price: product.price,
          shipping_price: product.shipping_price
        })
        .eq('id', product.id);
      
      if (error) throw error;
      setMessage({ type: 'success', text: 'Paramètres sauvegardés avec succès !' });
    } catch (error) {
      console.error('Error saving settings:', error);
      setMessage({ type: 'error', text: 'Erreur lors de la sauvegarde. Veuillez réessayer.' });
    } finally {
      setSaving(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <Loader2 className="h-12 w-12 animate-spin text-black" />
      </div>
    );
  }

  if (!product) {
    return (
      <div className="text-center p-8 bg-red-50 border border-red-200 rounded-lg">
        <AlertCircle className="mx-auto h-12 w-12 text-red-500" />
        <h2 className="mt-4 text-xl font-semibold text-red-800">Aucun produit actif trouvé</h2>
        <p className="mt-2 text-red-700">Impossible de charger les paramètres. Veuillez vous assurer qu&apos;un produit est marqué comme actif dans la base de données.</p>
      </div>
    );
  }

  return (
    <div>
      <div className="flex justify-between items-center mb-8">
        <h1 className="text-3xl font-bold text-black">Paramètres</h1>
        <button 
          onClick={handleSave}
          disabled={saving}
          className="bg-black text-white px-4 py-2 rounded-lg flex items-center space-x-2 hover:bg-gray-800 transition-colors disabled:opacity-50"
        >
          {saving ? <Loader2 size={20} className="animate-spin" /> : <Save size={20} />}
          <span>{saving ? 'Sauvegarde...' : 'Sauvegarder'}</span>
        </button>
      </div>

      {message && (
        <div className={`mb-6 p-4 rounded-lg ${message.type === 'success' ? 'bg-green-100 text-green-800' : 'bg-red-100 text-red-800'}`}>
          {message.text}
        </div>
      )}
      
      <div className="grid md:grid-cols-2 gap-6">
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center mb-4">
            <Package size={24} className="text-black mr-2" />
            <h3 className="text-xl font-semibold text-black">Produit</h3>
          </div>
          
          <div className="space-y-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Nom du produit
              </label>
              <input
                type="text"
                name="name"
                value={product.name}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black"
              />
            </div>
            
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Prix du produit (TND)
              </label>
              <input
                type="number"
                name="price"
                step="0.001"
                value={product.price}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black"
              />
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center mb-4">
            <Truck size={24} className="text-black mr-2" />
            <h3 className="text-xl font-semibold text-black">Livraison</h3>
          </div>
          
          <div className="space-y-4">
            <div>
              <label className="block text-sm font-medium text-gray-700 mb-2">
                Frais de livraison (TND)
              </label>
              <input
                type="number"
                name="shipping_price"
                step="0.001"
                value={product.shipping_price}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black"
              />
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center mb-4">
            <DollarSign size={24} className="text-black mr-2" />
            <h3 className="text-xl font-semibold text-black">Paiement</h3>
          </div>
          
          <div className="space-y-4">
            <div className="flex items-center justify-between p-4 border border-gray-300 rounded-lg">
              <div>
                <p className="font-medium text-black">Paiement à la livraison</p>
                <p className="text-gray-600 text-sm">Activé par défaut</p>
              </div>
              <div className="w-12 h-6 bg-green-500 rounded-full relative">
                <div className="w-4 h-4 bg-white rounded-full absolute top-1 right-1"></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Settings;
