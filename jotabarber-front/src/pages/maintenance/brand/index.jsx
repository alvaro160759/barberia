import { Helmet } from 'react-helmet-async';

import { CONFIG } from 'src/config-global';

import { BrandView } from 'src/sections/maintenance/brand/brand-view';

// ----------------------------------------------------------------------

export default function BrandPage() {
  return (
    <>
      <Helmet>
        <title> {`Imagenes de marca - ${CONFIG.site.name}`}</title>
      </Helmet>

      <BrandView />
    </>
  );
}
