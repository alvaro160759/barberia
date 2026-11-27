import Button from '@mui/material/Button';
import Dialog from '@mui/material/Dialog';
import TextField from '@mui/material/TextField';
import Typography from '@mui/material/Typography';
import DialogTitle from '@mui/material/DialogTitle';
import DialogActions from '@mui/material/DialogActions';
import DialogContent from '@mui/material/DialogContent';

export function CancelSaleDialog({ sale, reason, onReasonChange, onConfirm, onClose, cancelling }) {
  return (
    <Dialog open={!!sale} onClose={() => !cancelling && onClose()} maxWidth="xs" fullWidth>
      <DialogTitle>Anular venta {sale?.number ? `- ${sale.number}` : ''}</DialogTitle>
      <DialogContent dividers>
        <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
          Se revertirá el stock de los productos, los cobros registrados y la cita volverá a quedar confirmada.
        </Typography>
        <TextField
          label="Motivo de anulación"
          value={reason}
          onChange={(e) => onReasonChange(e.target.value)}
          fullWidth
          required
          multiline
          minRows={2}
          autoFocus
        />
      </DialogContent>
      <DialogActions>
        <Button onClick={onClose} disabled={cancelling}>Cancelar</Button>
        <Button
          variant="contained"
          color="error"
          onClick={onConfirm}
          disabled={cancelling || !reason.trim()}
        >
          {cancelling ? 'Anulando...' : 'Anular venta'}
        </Button>
      </DialogActions>
    </Dialog>
  );
}
