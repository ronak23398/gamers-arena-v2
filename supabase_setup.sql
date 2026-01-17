-- ========================================
-- GAMERS ARENA - SUPABASE DATABASE SETUP
-- ========================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ========================================
-- PROFILES TABLE (Extended user profiles)
-- ========================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
    username TEXT UNIQUE,
    full_name TEXT,
    avatar_url TEXT,
    bio TEXT,
    gaming_level INTEGER DEFAULT 1,
    experience_points INTEGER DEFAULT 0,
    achievements TEXT[] DEFAULT '{}',
    favorite_genres TEXT[] DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ========================================
-- GAMES TABLE
-- ========================================
CREATE TABLE IF NOT EXISTS public.games (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    genre TEXT NOT NULL,
    platform TEXT[] DEFAULT '{}',
    release_date DATE,
    developer TEXT,
    publisher TEXT,
    rating DECIMAL(3,2) CHECK (rating >= 0 AND rating <= 10),
    cover_image_url TEXT,
    screenshots TEXT[] DEFAULT '{}',
    trailer_url TEXT,
    is_featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ========================================
-- USER GAME LIBRARY
-- ========================================
CREATE TABLE IF NOT EXISTS public.user_games (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    game_id UUID REFERENCES public.games(id) ON DELETE CASCADE,
    status TEXT CHECK (status IN ('playing', 'completed', 'wishlist', 'abandoned')) DEFAULT 'wishlist',
    rating DECIMAL(3,2) CHECK (rating >= 0 AND rating <= 10),
    review TEXT,
    play_time_hours INTEGER DEFAULT 0,
    completion_percentage INTEGER DEFAULT 0 CHECK (completion_percentage >= 0 AND completion_percentage <= 100),
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, game_id)
);

-- ========================================
-- ACHIEVEMENTS TABLE
-- ========================================
CREATE TABLE IF NOT EXISTS public.achievements (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    icon_url TEXT,
    points INTEGER DEFAULT 0,
    requirement_type TEXT CHECK (requirement_type IN ('games_played', 'hours_played', 'reviews_written', 'completion_rate')) NOT NULL,
    requirement_value INTEGER NOT NULL,
    is_secret BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ========================================
-- USER ACHIEVEMENTS (Junction Table)
-- ========================================
CREATE TABLE IF NOT EXISTS public.user_achievements (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    achievement_id UUID REFERENCES public.achievements(id) ON DELETE CASCADE,
    unlocked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, achievement_id)
);

-- ========================================
-- FRIENDS TABLE
-- ========================================
CREATE TABLE IF NOT EXISTS public.friends (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    requester_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    addressee_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    status TEXT CHECK (status IN ('pending', 'accepted', 'blocked')) DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CHECK (requester_id != addressee_id),
    UNIQUE(requester_id, addressee_id)
);

-- ========================================
-- GAME REVIEWS TABLE
-- ========================================
CREATE TABLE IF NOT EXISTS public.reviews (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    game_id UUID REFERENCES public.games(id) ON DELETE CASCADE,
    rating DECIMAL(3,2) CHECK (rating >= 0 AND rating <= 10) NOT NULL,
    review_text TEXT,
    is_recommended BOOLEAN DEFAULT FALSE,
    helpful_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, game_id)
);

-- ========================================
-- GAME SESSIONS TABLE
-- ========================================
CREATE TABLE IF NOT EXISTS public.game_sessions (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    game_id UUID REFERENCES public.games(id) ON DELETE CASCADE,
    started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    ended_at TIMESTAMP WITH TIME ZONE,
    duration_minutes INTEGER,
    achievements_earned TEXT[] DEFAULT '{}',
    notes TEXT
);

-- ========================================
-- INDEXES FOR PERFORMANCE
-- ========================================

-- Profiles indexes
CREATE INDEX IF NOT EXISTS idx_profiles_username ON public.profiles(username);
CREATE INDEX IF NOT EXISTS idx_profiles_gaming_level ON public.profiles(gaming_level);

-- Games indexes
CREATE INDEX IF NOT EXISTS idx_games_genre ON public.games(genre);
CREATE INDEX IF NOT EXISTS idx_games_rating ON public.games(rating);
CREATE INDEX IF NOT EXISTS idx_games_featured ON public.games(is_featured);
CREATE INDEX IF NOT EXISTS idx_games_release_date ON public.games(release_date);

-- User games indexes
CREATE INDEX IF NOT EXISTS idx_user_games_user_id ON public.user_games(user_id);
CREATE INDEX IF NOT EXISTS idx_user_games_game_id ON public.user_games(game_id);
CREATE INDEX IF NOT EXISTS idx_user_games_status ON public.user_games(status);

-- Reviews indexes
CREATE INDEX IF NOT EXISTS idx_reviews_game_id ON public.reviews(game_id);
CREATE INDEX IF NOT EXISTS idx_reviews_rating ON public.reviews(rating);
CREATE INDEX IF NOT EXISTS idx_reviews_created_at ON public.reviews(created_at);

-- Friends indexes
CREATE INDEX IF NOT EXISTS idx_friends_requester ON public.friends(requester_id);
CREATE INDEX IF NOT EXISTS idx_friends_addressee ON public.friends(addressee_id);
CREATE INDEX IF NOT EXISTS idx_friends_status ON public.friends(status);

-- Game sessions indexes
CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON public.game_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_game_id ON public.game_sessions(game_id);
CREATE INDEX IF NOT EXISTS idx_sessions_started_at ON public.game_sessions(started_at);

-- ========================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ========================================

-- Enable RLS on all tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_games ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.friends ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.game_sessions ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view all profiles" ON public.profiles
    FOR SELECT USING (true);

CREATE POLICY "Users can update own profile" ON public.profiles
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" ON public.profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Games policies (public read access)
CREATE POLICY "Anyone can view games" ON public.games
    FOR SELECT USING (true);

-- User games policies
CREATE POLICY "Users can view own game library" ON public.user_games
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own game library" ON public.user_games
    FOR ALL USING (auth.uid() = user_id);

-- Achievements policies (public read access)
CREATE POLICY "Anyone can view achievements" ON public.achievements
    FOR SELECT USING (true);

-- User achievements policies
CREATE POLICY "Users can view own achievements" ON public.user_achievements
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "System can insert user achievements" ON public.user_achievements
    FOR INSERT WITH CHECK (true);

-- Friends policies
CREATE POLICY "Users can view own friends" ON public.friends
    FOR SELECT USING (auth.uid() = requester_id OR auth.uid() = addressee_id);

CREATE POLICY "Users can manage own friendships" ON public.friends
    FOR ALL USING (auth.uid() = requester_id OR auth.uid() = addressee_id);

-- Reviews policies
CREATE POLICY "Anyone can view reviews" ON public.reviews
    FOR SELECT USING (true);

CREATE POLICY "Users can manage own reviews" ON public.reviews
    FOR ALL USING (auth.uid() = user_id);

-- Game sessions policies
CREATE POLICY "Users can view own sessions" ON public.game_sessions
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own sessions" ON public.game_sessions
    FOR ALL USING (auth.uid() = user_id);

-- ========================================
-- TRIGGERS FOR AUTOMATIC UPDATES
-- ========================================

-- Update updated_at timestamp for profiles
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply triggers to tables with updated_at columns
CREATE TRIGGER handle_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_games_updated_at
    BEFORE UPDATE ON public.games
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_user_games_updated_at
    BEFORE UPDATE ON public.user_games
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_friends_updated_at
    BEFORE UPDATE ON public.friends
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER handle_reviews_updated_at
    BEFORE UPDATE ON public.reviews
    FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ========================================
-- FUNCTIONS FOR COMMON OPERATIONS
-- ========================================

-- Function to create user profile automatically after signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, username)
    VALUES (NEW.id, NEW.email);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create profile on user signup
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Function to get user's game library with game details
CREATE OR REPLACE FUNCTION public.get_user_library(user_uuid UUID)
RETURNS TABLE (
    game_id UUID,
    title TEXT,
    genre TEXT,
    rating DECIMAL,
    status TEXT,
    play_time_hours INTEGER,
    completion_percentage INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        g.id,
        g.title,
        g.genre,
        g.rating,
        ug.status,
        ug.play_time_hours,
        ug.completion_percentage
    FROM public.user_games ug
    JOIN public.games g ON ug.game_id = g.id
    WHERE ug.user_id = user_uuid
    ORDER BY ug.updated_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get user's gaming stats
CREATE OR REPLACE FUNCTION public.get_user_stats(user_uuid UUID)
RETURNS TABLE (
    total_games INTEGER,
    completed_games INTEGER,
    total_playtime INTEGER,
    average_rating DECIMAL,
    achievements_count INTEGER
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COUNT(DISTINCT ug.game_id),
        COUNT(DISTINCT CASE WHEN ug.status = 'completed' THEN ug.game_id END),
        COALESCE(SUM(ug.play_time_hours), 0),
        COALESCE(AVG(ug.rating), 0),
        COUNT(DISTINCT ua.achievement_id)
    FROM public.profiles p
    LEFT JOIN public.user_games ug ON p.id = ug.user_id
    LEFT JOIN public.user_achievements ua ON p.id = ua.user_id
    WHERE p.id = user_uuid;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ========================================
-- SAMPLE DATA (Optional - for testing)
-- ========================================

-- Insert sample achievements
INSERT INTO public.achievements (name, description, points, requirement_type, requirement_value) VALUES
('First Steps', 'Add your first game to your library', 10, 'games_played', 1),
('Casual Gamer', 'Play 10 different games', 50, 'games_played', 10),
('Dedicated Player', 'Log 100 hours of gameplay', 100, 'hours_played', 100),
('Game Critic', 'Write 5 game reviews', 25, 'reviews_written', 5),
('Completionist', 'Complete 5 games to 100%', 75, 'completion_rate', 500),
('Veteran Gamer', 'Reach level 10', 200, 'games_played', 50);

-- Insert sample games
INSERT INTO public.games (title, description, genre, platform, release_date, developer, rating, is_featured) VALUES
('The Legend of Heroes', 'Epic fantasy RPG with open world exploration', 'RPG', ARRAY['PC', 'PlayStation', 'Xbox'], '2023-05-15', 'Hero Studios', 8.5, true),
('Speed Rivals', 'High-octane racing game with realistic physics', 'Racing', ARRAY['PC', 'Xbox', 'PlayStation'], '2023-08-20', 'Speed Games', 7.8, true),
('Puzzle Master', 'Challenging puzzle game with 500+ levels', 'Puzzle', ARRAY['PC', 'Mobile'], '2023-02-10', 'Brain Games', 8.2, false),
('Battle Arena', 'Competitive multiplayer fighting game', 'Fighting', ARRAY['PC', 'PlayStation', 'Xbox'], '2023-11-01', 'Fight Studios', 7.5, true);

-- ========================================
-- STORAGE BUCKETS SETUP
-- ========================================

-- Create storage buckets for game assets
INSERT INTO storage.buckets (id, name, public) VALUES 
('game-covers', 'game-covers', true),
('avatars', 'avatars', true),
('screenshots', 'screenshots', true)
ON CONFLICT (id) DO NOTHING;

-- Storage policies
CREATE POLICY "Public game covers are viewable by everyone" ON storage.objects
    FOR SELECT USING (bucket_id = 'game-covers');

CREATE POLICY "Anyone can upload game covers" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'game-covers');

CREATE POLICY "Users can upload own avatar" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Avatars are viewable by everyone" ON storage.objects
    FOR SELECT USING (bucket_id = 'avatars');

-- ========================================
-- COMPLETION MESSAGE
-- ========================================

DO $$
BEGIN
    RAISE NOTICE '🎮 Gamers Arena database setup completed successfully!';
    RAISE NOTICE '📊 Created tables: profiles, games, user_games, achievements, user_achievements, friends, reviews, game_sessions';
    RAISE NOTICE '🔐 Applied Row Level Security policies';
    RAISE NOTICE '⚡ Created triggers and functions';
    RAISE NOTICE '🎯 Added sample data for testing';
    RAISE NOTICE '💾 Set up storage buckets for game assets';
END $$;
