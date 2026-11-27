import Card from '@mui/material/Card';
import Chip from '@mui/material/Chip';
import Table from '@mui/material/Table';
import TableRow from '@mui/material/TableRow';
import TableCell from '@mui/material/TableCell';
import TableBody from '@mui/material/TableBody';
import IconButton from '@mui/material/IconButton';
import Typography from '@mui/material/Typography';
import TableContainer from '@mui/material/TableContainer';

import { Iconify } from 'src/components/iconify';
import { Scrollbar } from 'src/components/scrollbar';
import {
  emptyRows,
  TableNoData,
  TableEmptyRows,
  TableHeadCustom,
  TablePaginationCustom,
} from 'src/components/table';

import { formatDate, formatMoney, getBarberName, STATUS_LABELS, getCustomerName } from '../utils/sale-utils';

const TABLE_HEAD = [
  { id: 'number', label: 'Número' },
  { id: 'sold_at', label: 'Fecha' },
  { id: 'customer_document', label: 'DNI' },
  { id: 'customer', label: 'Cliente' },
  { id: 'barber', label: 'Barbero' },
  { id: 'items', label: 'Items', align: 'center' },
  { id: 'total_amount', label: 'Total', align: 'center' },
  { id: 'status', label: 'Estado', align: 'center' },
  { id: 'acciones', label: 'Acciones', align: 'center', width: 140 },
];

export function SalesTable({ table, rows, onView, onEdit, onCancel, canEdit, canCancel }) {
  const notFound = !rows.length;

  return (
    <Card>
      <Scrollbar>
        <TableContainer sx={{ overflow: 'unset' }}>
          <Table sx={{ minWidth: 900 }}>
            <TableHeadCustom
              order={table.order}
              orderBy={table.orderBy}
              headLabel={TABLE_HEAD}
              rowCount={rows.length}
              onSort={table.onSort}
            />

            <TableBody>
              {rows
                .slice(
                  table.page * table.rowsPerPage,
                  table.page * table.rowsPerPage + table.rowsPerPage
                )
                .map((row) => (
                  <TableRow
                    key={row.id}
                    hover
                    sx={{ cursor: 'pointer' }}
                    onClick={() => onView(row)}
                  >
                    <TableCell>
                      <Typography variant="body2" fontWeight={600}>
                        {row.id ? `N° ${row.id}` : '-'}
                      </Typography>
                    </TableCell>
                    <TableCell>{formatDate(row.sold_at_local || row.sold_at)}</TableCell>
                    <TableCell>{row.customer_document || '-'}</TableCell>
                    <TableCell>{getCustomerName(row)}</TableCell>
                    <TableCell sx={{ whiteSpace: 'nowrap' }}>{getBarberName(row)}</TableCell>
                    <TableCell align="center">
                      {(Number(row.services_count) || 0) + (Number(row.products_count) || 0)}
                    </TableCell>
                    <TableCell align="center" fontWeight={600}>
                      {formatMoney(row.total_amount)}
                    </TableCell>
                    <TableCell align="center">
                      <Chip
                        size="small"
                        label={STATUS_LABELS[row.status] || row.status}
                        color={row.status === 'CONFIRMED' ? 'success' : row.status === 'CANCELLED' ? 'error' : 'default'}
                        variant="outlined"
                      />
                    </TableCell>
                    <TableCell align="center" sx={{ whiteSpace: 'nowrap' }}>
                      <IconButton size="small" onClick={(e) => { e.stopPropagation(); onView(row); }}>
                        <Iconify icon="mingcute:eye-line" />
                      </IconButton>
                      {canEdit && row.status === 'CONFIRMED' && (
                        <IconButton
                          size="small"
                          onClick={(e) => { e.stopPropagation(); onEdit(row); }}
                        >
                          <Iconify icon="mingcute:edit-2-line" />
                        </IconButton>
                      )}
                      {canCancel && row.status !== 'CANCELLED' && (
                        <IconButton
                          size="small"
                          color="error"
                          onClick={(e) => { e.stopPropagation(); onCancel(row); }}
                        >
                          <Iconify icon="mingcute:close-circle-line" />
                        </IconButton>
                      )}
                    </TableCell>
                  </TableRow>
                ))}

              <TableEmptyRows
                height={56}
                emptyRows={emptyRows(table.page, table.rowsPerPage, rows.length)}
              />

              <TableNoData notFound={notFound} />
            </TableBody>
          </Table>
        </TableContainer>
      </Scrollbar>

      <TablePaginationCustom
        page={table.page}
        dense={table.dense}
        count={rows.length}
        rowsPerPage={table.rowsPerPage}
        onPageChange={table.onChangePage}
        onChangeDense={table.onChangeDense}
        onRowsPerPageChange={table.onRowsPerPageChange}
      />
    </Card>
  );
}
