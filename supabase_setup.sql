-- Supabase Database Setup Script for K53 Simulator
-- Run this SQL in your Supabase SQL editor to create the required tables

-- Create users table to store user profiles
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    email TEXT,
    phone TEXT,
    first_login BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create sessions table to store chat sessions
CREATE TABLE IF NOT EXISTS public.sessions (
    id TEXT PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    history JSONB DEFAULT '[]'::JSONB,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE
);

-- Create shares table to track shared sessions
CREATE TABLE IF NOT EXISTS public.shares (
    id SERIAL PRIMARY KEY,
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    session_id TEXT REFERENCES public.sessions(id) ON DELETE CASCADE,
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_users_email ON public.users(email);
CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON public.sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_shares_user_id ON public.shares(user_id);
CREATE INDEX IF NOT EXISTS idx_shares_session_id ON public.shares(session_id);

-- Add comments to tables
COMMENT ON TABLE public.users IS 'Stores user profile information';
COMMENT ON TABLE public.sessions IS 'Stores chat session history';
COMMENT ON TABLE public.shares IS 'Tracks shared sessions for analytics';