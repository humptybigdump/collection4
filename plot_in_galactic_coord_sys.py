"""
Stadelmaier Oct 2020
"""

import numpy as np
import matplotlib.pyplot as plt
import astropy.coordinates as apc
import astropy.units as u
from astropy.visualization import astropy_mpl_style


if "__main__" == __name__:

    # creating a set of coordinate objects for the galactic plane
    galactic_plane_gal = apc.SkyCoord(l=np.linspace(-1.*np.pi, np.pi, 90)*u.rad, b=np.zeros(90,)*u.rad, frame="galactic")
    galactic_plane_icrs = galactic_plane_gal.transform_to("icrs")
    galactic_plane_sgal = galactic_plane_gal.transform_to("supergalactic")
    galactic_plane_fk5 = galactic_plane_gal.transform_to("fk5")

    # creating a set of coordinate objects for the galactic center
    galactic_center_gal = apc.SkyCoord(l=0.*u.rad, b=0.*u.rad, frame="galactic")
    galactic_center_icrs = galactic_center_gal.transform_to("icrs")
    galactic_center_sgal = galactic_center_gal.transform_to("supergalactic")
    galactic_center_fk5 = galactic_center_gal.transform_to("fk5")

    # creating a set of coordinate objects for the march equinox, this only approximately true !!!
    march_equinox_icrs = apc.SkyCoord(ra=0.*u.rad, dec=0.*u.rad, frame="icrs")
    march_equinox_gal = march_equinox_icrs.transform_to("galactic")
    march_equinox_sgal = march_equinox_icrs.transform_to("supergalactic")
    march_equinox_fk5 = march_equinox_icrs.transform_to("fk5")

    # virgo super cluster coordinates in equatorial (ICRS) representation from Wikipedia
    # https://en.wikipedia.org/wiki/Virgo_Cluster
    # Right ascension 12h 27m
    # Declination +12° 43′
    # -> easy way
    virgo_icrs = apc.SkyCoord('12:27 +12:43', unit=(u.hourangle, u.deg), frame="icrs")
    # -> converting manually
    ra_rad = 12*np.pi/12. + 27*np.pi/(12.*60.)
    dec_rad = np.deg2rad(12.) + 43.*np.pi/(10800.)
    coords2 = apc.SkyCoord(ra_rad*u.rad, dec_rad*u.rad)

    virgo_gal = virgo_icrs.transform_to("galactic")
    virgo_sgal = virgo_icrs.transform_to("supergalactic")
    virgo_fk5 = virgo_icrs.transform_to("fk5")

    print(virgo_icrs)
    print(coords2)
    print(virgo_gal)



    # visualization ------------------------------------------------------------------------------

    fig_size = 15
    legend_size = 12
    projection_style = "hammer" # hammer lambert mollweide aitoff

    plt.style.use(astropy_mpl_style)
    plt.figure(figsize=(1.5*fig_size, 1.2*fig_size))


    # --------------------------------------------------------------------------------------------

    plt.subplot(221, projection=projection_style)

    plt.title("Equatorial coordinates (Astronomy convention)", y=1.1)

    plt.plot((-1.*march_equinox_icrs.ra.rad)+np.pi, march_equinox_icrs.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="dimgray", label="March equinox", zorder=100)
    plt.plot((-1.*galactic_center_icrs.ra.rad)+np.pi, galactic_center_icrs.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="black", label="Galactic center", zorder=100)

    # we use 'right ascension' and 'declination' for coordinates in the icrs representation
    # the respective methods are .ra and .dec
    plt.plot((-1.*galactic_plane_icrs.ra.rad)+np.pi, galactic_plane_icrs.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="coral", alpha=0.5, label="Milky Way", zorder=1)
    plt.plot((-1.*virgo_icrs.ra.rad)+np.pi, virgo_icrs.dec.rad,
            linestyle="", marker="o", color="firebrick", label="Virgo Cluster")

    ticks = [30, 60, 90, 120, 150, 180, 210, 240, 270, 300, 330]
    ticks_strings = ["$%s^\\circ$"%str(i) for i in ticks]
    shift_ticks = [np.pi-np.deg2rad(i) for i in ticks]

    plt.xticks(shift_ticks, ticks_strings)

    plt.xlabel("R.A.")
    plt.ylabel("$\\delta$")
    plt.legend(fontsize=legend_size, loc=1)


    # --------------------------------------------------------------------------------------------

    plt.subplot(222, projection=projection_style)

    plt.title("Equatorial coordinates (FK5 convention)", y=1.1)

    plt.plot(march_equinox_fk5.ra.wrap_at(180.*u.deg).rad, march_equinox_fk5.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="dimgray", label="March equinox", zorder=100)
    plt.plot(galactic_center_fk5.ra.wrap_at(180.*u.deg).rad, galactic_center_fk5.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="black", label="Galactic center", zorder=100)

    plt.plot(galactic_plane_fk5.ra.wrap_at(180.*u.deg).rad, galactic_plane_fk5.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="coral", alpha=0.5, label="Milky Way", zorder=1)
    plt.plot(virgo_fk5.ra.wrap_at(180. * u.deg).rad , virgo_fk5.dec.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="firebrick", label="Virgo Cluster")

    plt.xlabel("R.A.")
    plt.ylabel("$\\delta$")
    plt.legend(fontsize=legend_size, loc=1)


    # --------------------------------------------------------------------------------------------

    plt.subplot(223, projection=projection_style)

    plt.title("Galactic coordinates", y=1.1)

    plt.plot(march_equinox_gal.l.wrap_at(180.*u.deg).rad, march_equinox_gal.b.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="dimgray", label="March equinox", zorder=100)
    plt.plot(galactic_center_gal.l.wrap_at(180.*u.deg).rad, galactic_center_gal.b.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="black", label="Galactic center", zorder=100)

    # in galactic coordinates the galactic longitude 'l' and latitude 'b' are the equivalent
    # to the geographic coordinate system. the corresponding methods are .l and .b
    plt.plot(galactic_plane_gal.l.wrap_at(180.*u.deg).rad, galactic_plane_gal.b.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="coral", alpha=0.5, label="Milky Way", zorder=1)
    plt.plot(virgo_gal.l.wrap_at(180. * u.deg).rad , virgo_gal.b.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="firebrick", label="Virgo Cluster")

    plt.xlabel("$l$")
    plt.ylabel("$b$")
    plt.legend(fontsize=legend_size, loc=1)


    # --------------------------------------------------------------------------------------------

    plt.subplot(224, projection=projection_style)

    plt.title("Super Galactic coordinates", y=1.1)

    plt.plot(march_equinox_sgal.sgl.wrap_at(180.*u.deg).rad, march_equinox_sgal.sgb.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="dimgray", label="March equinox", zorder=100)
    plt.plot(galactic_center_sgal.sgl.wrap_at(180.*u.deg).rad, galactic_center_sgal.sgb.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="black", label="Galactic center", zorder=100)

    # similar as for galactic coordinates, using sgl and sgb
    plt.plot(galactic_plane_sgal.sgl.wrap_at(180.*u.deg).rad, galactic_plane_sgal.sgb.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="coral", alpha=0.5, label="Milky Way", zorder=1)
    plt.plot(virgo_sgal.sgl.wrap_at(180. * u.deg).rad , virgo_sgal.sgb.wrap_at(180.*u.deg).rad,
            linestyle="", marker="o", color="firebrick", label="Virgo Cluster")

    plt.xlabel("SGL")
    plt.ylabel("SGB")
    plt.legend(fontsize=legend_size, loc=1)

    # --------------------------------------------------------------------------------------------

    plt.tight_layout()

    plt.savefig("./galactic_coord_sys.png")
    plt.show()
