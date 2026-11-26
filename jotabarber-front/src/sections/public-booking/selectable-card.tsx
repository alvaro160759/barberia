import type { ReactNode } from 'react';
import type { Theme, SxProps } from '@mui/material/styles';

import Card from '@mui/material/Card';
import CardContent from '@mui/material/CardContent';

interface SelectableCardProps {
  selected?: boolean;
  disabled?: boolean;
  onClick?: () => void;
  children: ReactNode;
  contentSx?: SxProps<Theme>;
}

export function SelectableCard({
  selected = false,
  disabled = false,
  onClick,
  children,
  contentSx,
}: SelectableCardProps) {
  return (
    <Card
      onClick={disabled ? undefined : onClick}
      sx={{
        cursor: disabled ? 'not-allowed' : 'pointer',
        height: 1,
        opacity: disabled ? 0.45 : 1,
        borderRadius: 2,
        border: (theme: any) => `1px solid ${selected ? '#EAB308' : theme.vars.palette.divider}`,
        borderWidth: selected ? 2 : 1,
        bgcolor: selected ? 'rgba(250, 204, 21, 0.12)' : disabled ? 'action.hover' : 'background.paper',
        boxShadow: selected ? 3 : 'none',
        transition: 'all 0.2s ease',
        '&:hover': disabled
          ? {}
          : {
              borderColor: '#EAB308',
              boxShadow: 3,
              transform: 'translateY(-1px)',
            },
      }}
    >
      <CardContent
        sx={{
          display: 'flex',
          alignItems: 'center',
          gap: 1.5,
          py: 1.5,
          '&:last-child': { pb: 1.5 },
          ...contentSx,
        }}
      >
        {children}
      </CardContent>
    </Card>
  );
}
