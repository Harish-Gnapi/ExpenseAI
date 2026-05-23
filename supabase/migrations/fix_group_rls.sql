-- ── filename: supabase/migrations/fix_group_rls.sql ──

-- Enable RLS on group_expenses
ALTER TABLE group_expenses ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if any to prevent conflicts
DROP POLICY IF EXISTS select_group_expenses ON group_expenses;
DROP POLICY IF EXISTS insert_group_expenses ON group_expenses;
DROP POLICY IF EXISTS update_group_expenses ON group_expenses;
DROP POLICY IF EXISTS delete_group_expenses ON group_expenses;

-- SELECT policy on group_expenses:
-- A user can view a group expense if:
-- 1. They created the associated group (groups.created_by_user_id = auth.uid()) OR
-- 2. Their user_id matches one of the members' id in the associated group
CREATE POLICY select_group_expenses ON group_expenses
  FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM groups
      WHERE groups.id = group_expenses.group_id
      AND (
        groups.created_by_user_id = auth.uid()::text
        OR groups.members @> jsonb_build_array(jsonb_build_object('id', auth.uid()::text))
      )
    )
  );

-- INSERT policy on group_expenses:
-- Authenticated users can insert group expenses if they are a member or creator of the associated group
CREATE POLICY insert_group_expenses ON group_expenses
  FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM groups
      WHERE groups.id = group_expenses.group_id
      AND (
        groups.created_by_user_id = auth.uid()::text
        OR groups.members @> jsonb_build_array(jsonb_build_object('id', auth.uid()::text))
      )
    )
  );

-- UPDATE policy on group_expenses:
-- Authenticated users can update group expenses if they are a member or creator of the associated group
CREATE POLICY update_group_expenses ON group_expenses
  FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM groups
      WHERE groups.id = group_expenses.group_id
      AND (
        groups.created_by_user_id = auth.uid()::text
        OR groups.members @> jsonb_build_array(jsonb_build_object('id', auth.uid()::text))
      )
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM groups
      WHERE groups.id = group_expenses.group_id
      AND (
        groups.created_by_user_id = auth.uid()::text
        OR groups.members @> jsonb_build_array(jsonb_build_object('id', auth.uid()::text))
      )
    )
  );

-- DELETE policy on group_expenses:
-- Authenticated users can delete group expenses if they are the admin (creator) of the associated group
CREATE POLICY delete_group_expenses ON group_expenses
  FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM groups
      WHERE groups.id = group_expenses.group_id
      AND groups.created_by_user_id = auth.uid()::text
    )
  );
