import React, { useState, useEffect } from 'react';
import { ShoppingBag, TrendingUp, Users, Package } from 'lucide-react';
import { supabase, type Order } from '../../lib/supabase';

const DashboardOverview: React.FC = () => {
  const [stats, setStats] = useState({
    todayOrders: 0,
    monthlyRevenue: 0,
    newCustomers: 0,
    stockRemaining: 0
  });
  const [recentOrders, setRecentOrders] = useState<Order[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchDashboardData();
  }, []);

  const fetchDashboardData = async () => {
    try {
      // Fetch today's orders
      const today = new Date().toISOString().split('T')[0];
      const { data: todayOrdersData } = await supabase
        .from('orders')
        .select('*')
        .gte('created_at', `${today}T00:00:00`)
        .lte('created_at', `${today}T23:59:59`);

      // Fetch this month's revenue
      const startOfMonth = new Date(new Date().getFullYear(), new Date().getMonth(), 1).toISOString();
      const { data: monthlyOrdersData } = await supabase
        .from('orders')
        .select('total_amount')
        .gte('created_at', startOfMonth)
        .eq('status', 'delivered');

      // Fetch recent customers
      const { data: customersData } = await supabase
        .from('customers')
        .select('*')
        .gte('created_at', startOfMonth);

      // Fetch product stock
      const { data: productData } = await supabase
        .from('products')
        .select('stock_quantity')
        .eq('is_active', true)
        .single();

      // Fetch recent orders with customer data
      const { data: ordersData } = await supabase
        .from('orders')
        .select(`
          *,
          customers (
            full_name
          )
        `)
        .order('created_at', { ascending: false })
        .limit(5);

      setStats({
        todayOrders: todayOrdersData?.length || 0,
        monthlyRevenue: monthlyOrdersData?.reduce((sum, order) => sum + order.total_amount, 0) || 0,
        newCustomers: customersData?.length || 0,
        stockRemaining: productData?.stock_quantity || 0
      });

      setRecentOrders(ordersData || []);
    } catch (error) {
      console.error('Error fetching dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'processing': return 'bg-yellow-100 text-yellow-800';
      case 'shipped': return 'bg-blue-100 text-blue-800';
      case 'delivered': return 'bg-green-100 text-green-800';
      case 'on-hold': return 'bg-gray-100 text-gray-800';
      case 'return': return 'bg-red-100 text-red-800';
      default: return 'bg-gray-100 text-gray-800';
    }
  };

  const getStatusLabel = (status: string) => {
    switch (status) {
      case 'processing': return 'En traitement';
      case 'shipped': return 'Expédié';
      case 'delivered': return 'Livré';
      case 'on-hold': return 'En attente';
      case 'return': return 'Retour';
      default: return status;
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-black"></div>
      </div>
    );
  }

  return (
    <div>
      <h1 className="text-3xl font-bold text-black mb-8">Tableau de bord</h1>
      
      <div className="grid md:grid-cols-4 gap-6 mb-8">
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-600 text-sm">Commandes aujourd&apos;hui</p>
              <p className="text-2xl font-bold text-black mt-1">{stats.todayOrders}</p>
            </div>
            <div className="bg-blue-500 p-3 rounded-lg">
              <ShoppingBag size={24} className="text-white" />
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-600 text-sm">Revenus du mois</p>
              <p className="text-2xl font-bold text-black mt-1">{stats.monthlyRevenue.toFixed(0)} TND</p>
            </div>
            <div className="bg-green-500 p-3 rounded-lg">
              <TrendingUp size={24} className="text-white" />
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-600 text-sm">Nouveaux clients</p>
              <p className="text-2xl font-bold text-black mt-1">{stats.newCustomers}</p>
            </div>
            <div className="bg-purple-500 p-3 rounded-lg">
              <Users size={24} className="text-white" />
            </div>
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-gray-600 text-sm">Stock restant</p>
              <p className="text-2xl font-bold text-black mt-1">{stats.stockRemaining}</p>
            </div>
            <div className="bg-orange-500 p-3 rounded-lg">
              <Package size={24} className="text-white" />
            </div>
          </div>
        </div>
      </div>
      
      <div className="grid md:grid-cols-2 gap-6">
        <div className="bg-white rounded-lg shadow-md p-6">
          <h3 className="text-xl font-semibold text-black mb-4">Commandes récentes</h3>
          <div className="space-y-4">
            {recentOrders.map((order) => (
              <div key={order.id} className="flex justify-between items-center p-4 bg-gray-50 rounded-lg">
                <div>
                  <p className="font-medium">{order.order_number}</p>
                  <p className="text-gray-600 text-sm">{order.customers?.full_name}</p>
                </div>
                <div className="text-right">
                  <p className="font-semibold">{order.total_amount.toFixed(3)} TND</p>
                  <span className={`px-2 py-1 rounded-full text-xs ${getStatusColor(order.status)}`}>
                    {getStatusLabel(order.status)}
                  </span>
                </div>
              </div>
            ))}
          </div>
        </div>
        
        <div className="bg-white rounded-lg shadow-md p-6">
          <h3 className="text-xl font-semibold text-black mb-4">Activité récente</h3>
          <div className="space-y-4">
            <div className="flex items-center space-x-3">
              <div className="w-2 h-2 bg-green-500 rounded-full"></div>
              <p className="text-gray-600">Nouvelle commande reçue</p>
              <span className="text-xs text-gray-400">Il y a 5 min</span>
            </div>
            <div className="flex items-center space-x-3">
              <div className="w-2 h-2 bg-blue-500 rounded-full"></div>
              <p className="text-gray-600">Commande expédiée</p>
              <span className="text-xs text-gray-400">Il y a 1h</span>
            </div>
            <div className="flex items-center space-x-3">
              <div className="w-2 h-2 bg-purple-500 rounded-full"></div>
              <p className="text-gray-600">Nouveau client inscrit</p>
              <span className="text-xs text-gray-400">Il y a 2h</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default DashboardOverview;
