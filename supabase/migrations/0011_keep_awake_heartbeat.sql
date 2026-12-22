CREATE TABLE "heartbeats" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
ALTER TABLE "heartbeats" ENABLE ROW LEVEL SECURITY;--> statement-breakpoint
-- Called by .github/workflows/keep-db-awake.yml with the public key. It writes
-- one row and keeps only the last 30 days, so the table stays tiny. It takes no
-- input and returns only a count, so anonymous callers can do nothing else.
CREATE OR REPLACE FUNCTION public.heartbeat()
RETURNS integer
LANGUAGE plpgsql
VOLATILE
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  total integer;
BEGIN
  INSERT INTO public.heartbeats DEFAULT VALUES;
  DELETE FROM public.heartbeats WHERE created_at < now() - interval '30 days';
  SELECT count(*) INTO total FROM public.heartbeats;
  RETURN total;
END;
$$;
--> statement-breakpoint
REVOKE ALL ON FUNCTION public.heartbeat() FROM PUBLIC;
--> statement-breakpoint
GRANT EXECUTE ON FUNCTION public.heartbeat() TO anon, authenticated;
