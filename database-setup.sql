-- SONIQ Database Setup Script
-- Run this in your Supabase SQL Editor

-- Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  org_id UUID REFERENCES orgs(id) NOT NULL,
  voip_user_id UUID REFERENCES voip_users(id),
  display_name TEXT,
  extension TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id)
);

-- Enable RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Policy: Users can read their own profile
CREATE POLICY "Users can read own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = user_id);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = user_id);

-- Trigger to auto-create profile on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (user_id, display_name)
  VALUES (NEW.id, NEW.raw_user_meta_data->>'display_name');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Insert sample branding data for testing
INSERT INTO org_branding (org_id, primary_color, accent_color, logo_url)
VALUES (
  'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
  '#0066CC',
  '#FF6B00',
  'https://via.placeholder.com/150/0066CC/FFFFFF?text=SONIQ'
) ON CONFLICT (org_id) DO UPDATE SET
  primary_color = EXCLUDED.primary_color,
  accent_color = EXCLUDED.accent_color,
  logo_url = EXCLUDED.logo_url;
