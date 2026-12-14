import streamlit as st

from utils.constants import STYLING_PATH
from utils.path_helpers import PICT_PATH


st.set_page_config(
    page_title="ATP 2025",
    page_icon="🎾",  # This create an icon for tab browser.
    layout="wide",
    initial_sidebar_state="expanded",
)

# Laddar filen för hela appen
st.html(STYLING_PATH / "app.css")
st.logo(PICT_PATH / "serve_stream_logo.svg", size="large")

pages = [
    st.Page("pages/home.py", title="ATP-Tour overview", visibility="hidden"),
    st.Page("pages/tournaments.py", title="Tournaments", visibility="hidden"),
    st.Page("pages/match_stats.py", title="Match stats", visibility="hidden"),
]

pg = st.navigation(pages, position="top")
pg.run()
