import React, { useState } from 'react';
import { supabase, Product } from '../lib/supabase';
import { Loader2 } from 'lucide-react';

const tunisianGovernorates = [
  'Tunis', 'Ariana', 'Ben Arous', 'Manouba', 'Nabeul', 'Zaghouan', 'Bizerte',
  'Béja', 'Jendouba', 'Kef', 'Siliana', 'Sousse', 'Monastir', 'Mahdia',
  'Sfax', 'Kairouan', 'Kasserine', 'Sidi Bouzid', 'Gabès', 'Medenine',
  'Tataouine', 'Gafsa', 'Tozeur', 'Kebili'
];

interface OrderFormProps {
  product: Product;
}

const OrderForm: React.FC<OrderFormProps> = ({ product }) => {
  const [formData, setFormData] = useState({
    fullName: '',
    phone: '',
    email: '',
    governorate: '',
    address: ''
  });
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitMessage, setSubmitMessage] = useState('');

  const handleInputChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>) => {
    setFormData({
      ...formData,
      [e.target.name]: e.target.value
    });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);
    setSubmitMessage('');

    try {
      // Upsert customer: Creates a new customer or updates an existing one based on the phone number.
      const { data: customer, error: customerError } = await supabase
        .from('customers')
        .upsert({
          full_name: formData.fullName,
          phone: formData.phone,
          email: formData.email || null,
          governorate: formData.governorate,
          address: formData.address,
          updated_at: new Date().toISOString()
        }, {
          onConflict: 'phone',
          ignoreDuplicates: false,
        })
        .select()
        .single();

      if (customerError) throw customerError;

      const totalAmount = product.price + product.shipping_price;

      // Create order
      const { data: order, error: orderError } = await supabase
        .from('orders')
        .insert({
          customer_id: customer.id,
          total_amount: totalAmount,
          shipping_amount: product.shipping_price,
          status: 'processing',
          payment_method: 'cash_on_delivery',
          payment_status: 'pending'
        })
        .select()
        .single();

      if (orderError || !order) throw orderError || new Error("Order creation failed.");

      // Create order item
      const { error: orderItemError } = await supabase
        .from('order_items')
        .insert({
          order_id: order.id,
          product_id: product.id,
          quantity: 1,
          unit_price: product.price,
          total_price: product.price
        });

      if (orderItemError) throw orderItemError;

      setSubmitMessage(`Commande confirmée ! Numéro de commande: ${order.order_number}`);
      setFormData({
        fullName: '',
        phone: '',
        email: '',
        governorate: '',
        address: ''
      });

    } catch (error) {
      console.error('Error submitting order:', error);
      setSubmitMessage('Erreur lors de la commande. Veuillez réessayer.');
    } finally {
      setIsSubmitting(false);
    }
  };

  const totalPrice = product.price + product.shipping_price;

  return (
    <section id="order-form" className="py-16 px-6 bg-gray-50">
      <div className="max-w-2xl mx-auto">
        <div className="bg-white rounded-xl shadow-lg border border-gray-200 p-8">
          <h2 className="text-3xl font-bold text-black mb-8 text-center">
            Commander votre Mystery Box
          </h2>
          
          {submitMessage && (
            <div className={`mb-6 p-4 rounded-lg ${
              submitMessage.includes('confirmée') 
                ? 'bg-green-100 text-green-800 border border-green-200' 
                : 'bg-red-100 text-red-800 border border-red-200'
            }`}>
              {submitMessage}
            </div>
          )}
          
          <form onSubmit={handleSubmit} className="space-y-6">
            <div>
              <label htmlFor="fullName" className="block text-sm font-medium text-gray-700 mb-2">
                Nom et Prénom *
              </label>
              <input
                type="text"
                id="fullName"
                name="fullName"
                required
                value={formData.fullName}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black transition-colors"
                placeholder="Votre nom complet"
                disabled={isSubmitting}
              />
            </div>
            
            <div>
              <label htmlFor="phone" className="block text-sm font-medium text-gray-700 mb-2">
                Numéro de téléphone *
              </label>
              <input
                type="tel"
                id="phone"
                name="phone"
                required
                value={formData.phone}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black transition-colors"
                placeholder="+216 XX XXX XXX"
                disabled={isSubmitting}
              />
            </div>
            
            <div>
              <label htmlFor="email" className="block text-sm font-medium text-gray-700 mb-2">
                Email (optionnel)
              </label>
              <input
                type="email"
                id="email"
                name="email"
                value={formData.email}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black transition-colors"
                placeholder="votre@email.com"
                disabled={isSubmitting}
              />
            </div>
            
            <div>
              <label htmlFor="governorate" className="block text-sm font-medium text-gray-700 mb-2">
                Gouvernorat *
              </label>
              <select
                id="governorate"
                name="governorate"
                required
                value={formData.governorate}
                onChange={handleInputChange}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black transition-colors"
                disabled={isSubmitting}
              >
                <option value="">Sélectionnez votre gouvernorat</option>
                {tunisianGovernorates.map((gov) => (
                  <option key={gov} value={gov}>{gov}</option>
                ))}
              </select>
            </div>
            
            <div>
              <label htmlFor="address" className="block text-sm font-medium text-gray-700 mb-2">
                Adresse complète *
              </label>
              <textarea
                id="address"
                name="address"
                required
                value={formData.address}
                onChange={handleInputChange}
                rows={3}
                className="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-black focus:border-black transition-colors"
                placeholder="Votre adresse complète pour la livraison"
                disabled={isSubmitting}
              />
            </div>
            
            <div className="bg-gray-50 p-6 rounded-lg border">
              <h3 className="font-semibold text-gray-900 mb-4">Résumé de la commande</h3>
              <div className="space-y-3">
                <div className="flex justify-between">
                  <span>Mystery Box Boxu</span>
                  <span>{product.price.toFixed(3)} TND</span>
                </div>
                <div className="flex justify-between">
                  <span>Frais de livraison</span>
                  <span>{product.shipping_price.toFixed(3)} TND</span>
                </div>
                <hr className="border-gray-300" />
                <div className="flex justify-between font-bold text-lg">
                  <span>Total</span>
                  <span>{totalPrice.toFixed(3)} TND</span>
                </div>
              </div>
            </div>
            
            <button
              type="submit"
              disabled={isSubmitting}
              className="w-full bg-black text-white py-4 rounded-lg font-semibold text-lg hover:bg-gray-800 transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center justify-center space-x-2"
            >
              {isSubmitting ? (
                <>
                  <Loader2 size={20} className="animate-spin" />
                  <span>Traitement en cours...</span>
                </>
              ) : (
                <span>Commander Maintenant</span>
              )}
            </button>
          </form>
        </div>
      </div>
    </section>
  );
};

export default OrderForm;
